import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:survey_flow/survey_flow.dart';

import 'helpers.dart';

const _text = 'A long text that needs more than one line on a small screen';
const _options = [
  SelectOption(text: _text, description: _text, value: 1),
  SelectOption(text: 'Blue', value: 2),
];
const _skip = StepButton.skip(text: 'Skip this question');

void main() {
  testWidgets('a selected option is announced as selected', (tester) async {
    await pumpSurvey(tester, const [
      MultiSelectStep(title: 'Colors', options: _options),
    ]);
    SemanticsNode blue() => tester.getSemantics(find.text('Blue'));
    expect(
      blue(),
      isSemantics(label: 'Blue', isButton: true, isSelected: false),
    );

    await tapText(tester, 'Blue');

    expect(
      blue(),
      isSemantics(label: 'Blue', isButton: true, isSelected: true),
    );
  });

  testWidgets('the title is a heading', (tester) async {
    await pumpSurvey(tester, const [InformationStep(title: 'Hello')]);

    expect(
      tester.getSemantics(find.text('Hello')),
      isSemantics(label: 'Hello', isHeader: true),
    );
  });

  testWidgets('a screen reader can open the date picker', (tester) async {
    await pumpSurvey(tester, const [DateRequestStep(title: 'Birthday')]);

    final node = tester.getSemantics(find.byType(TextField));
    expect(node.label, contains('Birthday'));
    tester.semantics.tap(find.semantics.byLabel(RegExp('Birthday')).last);
    await tester.pumpAndSettle();

    expect(find.byType(DatePickerDialog), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('a text field is announced with the title', (tester) async {
    await pumpSurvey(tester, const [TextRequestStep(title: 'Name')]);

    tester.semantics.tap(find.semantics.byLabel(RegExp('Name')).last);
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(tester.testTextInput.isVisible, isTrue);
  });

  const reduced = {
    'Android': FakeAccessibilityFeatures(disableAnimations: true),
    'iOS': FakeAccessibilityFeatures(reduceMotion: true),
  };
  for (final MapEntry(key: name, value: features) in reduced.entries) {
    testWidgets('with Reduce Motion on $name the next step is shown at once', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue = features;
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await pumpSurvey(tester, const [
        InformationStep(title: 'First'),
        InformationStep(title: 'Second'),
      ]);

      await tester.tap(find.text('Next'));
      await tester.pump();

      expect(find.text('First'), findsNothing);
      expect(tester.getTopLeft(find.byType(StepContainer)).dx, 0);
    });
  }

  testWidgets('default colors have enough contrast', (tester) async {
    await pumpSurvey(tester, const [
      MultiSelectStep(
        title: 'Colors',
        options: [
          SelectOption(text: 'Red', description: 'Warm', value: 1),
          SelectOption(text: 'Blue', description: 'Cold', value: 2),
        ],
      ),
    ]);
    await tapText(tester, 'Red');

    await expectLater(tester, meetsGuideline(textContrastGuideline));
  });

  testWidgets('buttons and selected options are visible in a dark theme', (
    tester,
  ) async {
    final theme = ThemeData.dark();
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: SurveyFlow(
          initialSteps: const [
            MultiSelectStep(title: 'Colors', options: _options),
          ],
          onFinish: () {},
        ),
      ),
    );

    await tapText(tester, 'Blue');

    for (final text in ['Next', 'Blue']) {
      final button = tester.widget<ButtonStyleButton>(
        find.ancestor(
          of: find.text(text),
          matching: find.bySubtype<ButtonStyleButton>(),
        ),
      );
      final background = button.style!.backgroundColor!.resolve({})!;
      expect(background, isNot(theme.scaffoldBackgroundColor), reason: text);
      final contrast = 1.05 / (background.computeLuminance() + 0.05);
      expect(contrast, greaterThan(4.5), reason: text); // with the white text
    }
  });

  testWidgets('a change of Reduce Motion does not restart a modal survey', (
    tester,
  ) async {
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pumpModalSurvey(tester, const [
      InformationStep(title: 'First'),
      InformationStep(title: 'Second'),
    ]);
    await tapText(tester, 'Next');

    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    await tester.pumpAndSettle();

    expect(find.text('First'), findsNothing);
    expect(find.text('Second'), findsOneWidget);
  });

  group('no overflow at 200% text size:', () {
    const steps = <String, SurveyStep>{
      'information': InformationStep(
        title: _text,
        description: _text,
        secondaryButton: _skip,
      ),
      'horizontal buttons': InformationStep(
        title: _text,
        secondaryButton: _skip,
        buttonsAlignment: ButtonsAlignment.horizontal,
      ),
      'single select': SingleSelectStep(title: _text, options: _options),
      'multi select': MultiSelectStep(title: _text, options: _options),
      'text': TextRequestStep(
        title: _text,
        description: _text,
        secondaryButton: _skip,
      ),
      'unknown': UnknownStep(title: _text),
    };

    for (final MapEntry(key: name, value: step) in steps.entries) {
      for (final width in SFButtonWidth.values) {
        testWidgets('$name, ${width.name} buttons', (tester) async {
          setScreen(tester, const Size(320, 568), textScale: 2);

          await pumpSurvey(
            tester,
            [step],
            themeData: SurveyFlowThemeData(
              buttonStyles: SFButtonStyles(buttonWidth: width),
            ),
          );

          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
