import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:survey_composer/src/model/sample_survey.dart';
import 'package:survey_composer/src/model/step_json.dart';
import 'package:survey_composer/src/model/survey_document.dart';
import 'package:survey_composer/src/ui/composer_app.dart';
import 'package:survey_composer/src/ui/flow/flow_panel.dart';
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
}
