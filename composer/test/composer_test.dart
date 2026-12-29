import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:survey_composer/src/model/sample_survey.dart';
import 'package:survey_composer/src/model/step_json.dart';
import 'package:survey_composer/src/model/survey_document.dart';
import 'package:survey_composer/src/ui/composer_app.dart';
import 'package:survey_composer/src/ui/flow/flow_panel.dart';
import 'package:survey_composer/src/ui/flow/step_card.dart';
import 'package:survey_composer/src/ui/preview/survey_preview.dart';

final Finder _preview = find.byType(SurveyPreview);
final Finder _flow = find.byType(FlowPanel);

Finder _inPreview(String text) =>
    find.descendant(of: _preview, matching: find.text(text));

Finder _inFlow(String text) =>
    find.descendant(of: _flow, matching: find.text(text));

Future<SurveyDocument> _open(
  WidgetTester tester, {
  List<Json> steps = sampleSurvey,
  Size size = const Size(1440, 1600),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final SurveyDocument document = SurveyDocument(steps);
  await tester.pumpWidget(ComposerApp(document: document));
  await tester.pumpAndSettle();
  return document;
}

void main() {
  testWidgets('shows the steps, the conditions and the first step', (
    tester,
  ) async {
    await _open(tester);

    expect(_inFlow('6 steps'), findsOneWidget);
    expect(_inFlow('→ Thank you'), findsOneWidget);
    expect(_inFlow('if > 0 → What do you like?'), findsOneWidget);
    expect(_inFlow('if not → next step'), findsOneWidget);
    expect(_inFlow('☐ Swimming'), findsOneWidget);
    expect(_inPreview('Start'), findsOneWidget);
  });

  testWidgets('a condition works in the preview and selects the step', (
    tester,
  ) async {
    final SurveyDocument document = await _open(tester);

    await tester.tap(_inPreview('Start'));
    await tester.pumpAndSettle();
    expect(document.selected, 1);
    await tester.tap(_inPreview('I only look around'));
    await tester.pumpAndSettle();
    expect(document.selected, 5);
    await tester.tap(_inPreview('Finish'));
    await tester.pumpAndSettle();

    expect(_inPreview('End of the survey'), findsOneWidget);
    expect(_inPreview('look'), findsOneWidget);
  });

  testWidgets('the preview shows the step that is selected in the flow', (
    tester,
  ) async {
    await _open(tester);

    await tester.tap(_inFlow('What stops you?'));
    await tester.pumpAndSettle();

    expect(_inPreview('What stops you?'), findsOneWidget);
    expect(
      find.widgetWithText(TextFormField, 'What stops you?'),
      findsOneWidget,
    );
  });

  testWidgets('an edit changes the flow, the preview and the JSON', (
    tester,
  ) async {
    final SurveyDocument document = await _open(tester);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Welcome'),
      'Hello',
    );
    await tester.pumpAndSettle();

    expect(_inFlow('Hello'), findsOneWidget);
    expect(_inPreview('Hello'), findsOneWidget);
    expect(document.json, contains('"title": "Hello"'));

    await tester.tap(find.byTooltip('Undo'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextFormField, 'Welcome'), findsOneWidget);
  });

  testWidgets('every step type has an editor and a preview', (tester) async {
    final SurveyDocument document = await _open(tester, steps: const []);

    for (final String type in [...stepTypeNames.keys, 'customStep']) {
      document.addStep(type);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        _inPreview('${document.selectedStep!['title']}'),
        findsOneWidget,
        reason: type,
      );
    }
  });

  testWidgets('adds a condition to a button', (tester) async {
    final SurveyDocument document = await _open(tester);
    document.select(3);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add condition').first);
    await tester.pumpAndSettle();

    expect(document.steps[3]['primaryButton']['navigationConditions'], [
      {'type': 'notEmpty', 'nextStepId': 'done'},
    ]);
    expect(_inFlow('if answered → Thank you'), findsOneWidget);
  });

  testWidgets('drag and drop moves a step to where it is dropped', (
    tester,
  ) async {
    final SurveyDocument document = await _open(tester);

    final TestGesture gesture = await tester.startGesture(
      tester.getCenter(find.byTooltip('Drag to move').first),
    );
    await tester.pump(const Duration(milliseconds: 100));
    for (int i = 0; i < 10; i++) {
      await gesture.moveBy(const Offset(0, 20));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await gesture.up();
    await tester.pumpAndSettle();

    expect(document.steps[0]['id'], 'goal');
    expect(document.steps[1]['id'], 'welcome');
    expect(document.selected, 1);
  });

  testWidgets('a small screen has tabs and no overflow', (tester) async {
    await _open(tester, size: const Size(390, 844));

    expect(_inFlow('Welcome'), findsOneWidget);
    for (final String tab in ['Edit step', 'Preview']) {
      await tester.tap(find.text(tab));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('import replaces the survey, and a mistake shows a message', (
    tester,
  ) async {
    final SurveyDocument document = await _open(tester);
    await tester.tap(find.text('Import JSON'));
    await tester.pumpAndSettle();
    final Finder field = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );

    await tester.enterText(field, '{}');
    await tester.tap(find.text('Import'));
    await tester.pumpAndSettle();
    expect(find.textContaining('must be a list'), findsOneWidget);

    await tester.enterText(
      field,
      '[{"stepType":"information","title":"Imported"}]',
    );
    await tester.tap(find.text('Import'));
    await tester.pumpAndSettle();
    expect(document.steps.single['title'], 'Imported');
    expect(_inPreview('Imported'), findsOneWidget);
  });

  testWidgets('a rule without a correct value does not break the preview', (
    tester,
  ) async {
    final SurveyDocument document = await _open(tester);
    document.select(3);
    final Json button = document.steps[3]['primaryButton'];

    for (final Json rule in [
      {'type': 'matches'},
      {'type': 'matches', 'value': '('},
      {'type': 'lengthMoreThan'},
    ]) {
      document.edit(() {
        button['predicate'] = rule;
        button['navigationConditions'] = [
          {...rule, 'nextStepId': 'done'},
        ];
      });
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$rule');
    }

    await tester.tap(_inPreview('Next'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(document.selected, 4);
    expect(document.json, contains('"lengthMoreThan"'));
  });

  testWidgets('the key of a custom action can start with a known name', (
    tester,
  ) async {
    final SurveyDocument document = await _open(
      tester,
      steps: [
        {
          ...newStep('information', 'a'),
          'primaryButton': newButton('Next', action: 'action:custom'),
        },
      ],
    );
    final Json button = document.steps.first['primaryButton'];
    final Finder field = find.widgetWithText(
      TextFormField,
      'Key of the custom action',
    );

    for (final String key in ['custom', 'action:next', 'action:nextPage']) {
      await tester.enterText(field, key);
      await tester.pumpAndSettle();
      expect(field, findsOneWidget, reason: key);
    }

    expect(button['action'], 'action:nextPage');
  });

  testWidgets('a number field refuses numbers that JSON does not have', (
    tester,
  ) async {
    final SurveyDocument document = await _open(tester);
    document.select(4);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Minimum to select'),
      'Infinity',
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Write a number'), findsOneWidget);
  });

  testWidgets('adds a condition when the imported list is null', (
    tester,
  ) async {
    final SurveyDocument document = await _open(
      tester,
      steps: [
        {
          ...newStep('textRequest', 'a'),
          'primaryButton': {...newButton('Next'), 'navigationConditions': null},
        },
        newStep('information', 'b'),
      ],
    );

    await tester.tap(find.text('Add condition').first);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(document.steps.first['primaryButton']['navigationConditions'], [
      {'type': 'notEmpty', 'nextStepId': 'b'},
    ]);
  });

  testWidgets('an edit of the title keeps the JSON that is not applied', (
    tester,
  ) async {
    await _open(tester, steps: [newStep('customStep', 'a')]);
    const String json = '{"stepType":"rating","title":"Rate","stars":5}';
    await tester.enterText(find.byType(TextField).last, json);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'A custom step'),
      'Hello',
    );
    await tester.pumpAndSettle();

    expect(find.text(json), findsOneWidget);
  });

  testWidgets('Ctrl+Z in the JSON of a custom step undoes only its text', (
    tester,
  ) async {
    final SurveyDocument document = await _open(tester, steps: const []);
    document.addStep('customStep');
    await tester.pumpAndSettle();
    final Finder field = find.byType(TextField).last;
    await tester.tap(field);
    await tester.pump(const Duration(seconds: 1));
    await tester.enterText(field, 'first');
    await tester.pump(const Duration(seconds: 1));
    await tester.enterText(field, 'second');
    await tester.pump(const Duration(seconds: 1));

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();

    expect(document.steps, hasLength(1));
    expect(find.text('first'), findsOneWidget);
  });

  testWidgets('a number stays a number when the user edits it', (tester) async {
    final SurveyDocument document = await _open(
      tester,
      steps: [
        {
          ...newStep('singleSelect', 'a'),
          'options': [
            {'text': 'Three', 'value': 3},
          ],
        },
      ],
    );
    final Finder field = find.widgetWithText(
      TextFormField,
      'Value in the results',
    );

    await tester.enterText(field, '');
    await tester.enterText(field, '4');
    await tester.pumpAndSettle();

    expect(document.steps.single['options'][0]['value'], 4);
  });

  testWidgets('many conditions leave space for the cards', (tester) async {
    final List<Json> steps = [
      for (int i = 0; i < 60; i++)
        newStep('information', 's$i')
          ..['primaryButton'] = {
            'text': 'Next',
            'action': 'action:next',
            'navigationConditions': [
              {'nextStepId': 's${(i + 30) % 60}'},
            ],
          },
    ];

    await _open(tester, steps: steps, size: const Size(390, 844));

    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(StepCard).first).width, greaterThan(200));
  });

  testWidgets('the buttons of a custom step work in the preview', (
    tester,
  ) async {
    final SurveyDocument document = await _open(
      tester,
      steps: [
        {
          ...newStep('rating', 'a'),
          'primaryButton': {
            'text': 'Rate',
            'action': 'action:next',
            'navigationConditions': [
              {'nextStepId': 'c'},
            ],
          },
          'secondaryButton': null,
        },
        newStep('information', 'b'),
        newStep('information', 'c'),
      ],
    );

    await tester.tap(_inPreview('Rate'));
    await tester.pumpAndSettle();

    expect(document.selected, 2);
  });

  testWidgets('a click on the selected step leaves the end page', (
    tester,
  ) async {
    await _open(tester, steps: [newStep('information', 'a')]);
    await tester.tap(_inPreview('Next'));
    await tester.pumpAndSettle();
    expect(_inPreview('End of the survey'), findsOneWidget);

    await tester.tap(_inFlow('A new information step'));
    await tester.pumpAndSettle();

    expect(_inPreview('A new information step'), findsOneWidget);
  });

  testWidgets('an absent answer type shows the type of the package', (
    tester,
  ) async {
    await _open(tester, steps: [newStep('numberRequest', 'a')..remove('type')]);

    expect(find.text('Whole number'), findsOneWidget);
  });

  testWidgets('the undo keys work after a click in the flow', (tester) async {
    final SurveyDocument document = await _open(tester);
    final String before = document.json;
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Welcome'),
      'Hello',
    );
    await tester.tap(_inFlow('What stops you?'));
    await tester.pumpAndSettle();

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();

    expect(document.json, before);
  });
}
