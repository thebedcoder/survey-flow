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

  const dark = SFColors(background: Color(0xff1e1f1f), option: Colors.black26);
  const light = SFColors(background: Colors.white, option: Colors.white);
  final themes = <String, (ThemeData, SFColors)>{
    'dark app': (ThemeData.dark(), const SFColors()),
    'dark survey in a light app': (ThemeData.light(), dark),
    'light survey in a dark app': (ThemeData.dark(), light),
    'survey with a strong color': (
      ThemeData.light(),
      const SFColors(background: Colors.green),
    ),
  };
  for (final MapEntry(key: name, value: (theme, colors)) in themes.entries) {
    for (final step in const [
      MultiSelectStep(
        title: 'Title',
        description: 'Description',
        options: [SelectOption(text: 'Red', description: 'Warm', value: 1)],
      ),
      TextRequestStep(
        title: 'Title',
        description: 'Description',
        secondaryButton: StepButton.skip(text: 'Skip'),
      ),
    ]) {
      testWidgets('text is readable: $name, ${step.runtimeType}', (
        tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: SurveyFlow(
              initialSteps: [step],
              themeData: SurveyFlowThemeData(colors: colors),
              onFinish: () {},
            ),
          ),
        );
        if (step is TextRequestStep) {
          await tester.enterText(find.byType(TextField), 'Ada');
          await tester.pumpAndSettle();
        }

        await expectLater(tester, meetsGuideline(textContrastGuideline));
      });
    }
  }

  testWidgets('text is readable in a modal survey in a dark app', (
    tester,
  ) async {
    await pumpModalSurvey(tester, const [
      MultiSelectStep(title: 'Title', description: 'Text', options: _options),
    ], theme: ThemeData.dark());

    await expectLater(tester, meetsGuideline(textContrastGuideline));
  });

  const lightFill = InputDecoration(filled: true, fillColor: Colors.white);
  const skip = StepButton.skip(style: StepButtonStyle.elevated);
  const optionStep = MultiSelectStep(title: 'Title', options: _options);
  const textStep = TextRequestStep(title: 'Title', hint: 'Hint');
  final filledTheme = ThemeData(
    inputDecorationTheme: const InputDecorationThemeData(
      filled: true,
      fillColor: Colors.white,
    ),
  );
  final surfaces = <String, (ThemeData, SurveyFlowThemeData, SurveyStep)>{
    'light option buttons in a dark app': (
      ThemeData.dark(),
      SurveyFlowThemeData(
        buttonStyles: SFButtonStyles(
          selectOption: OutlinedButton.styleFrom(backgroundColor: Colors.white),
        ),
      ),
      optionStep,
    ),
    'an elevated secondary button of a dark survey in a light app': (
      ThemeData.light(),
      const SurveyFlowThemeData(colors: dark),
      const TextRequestStep(title: 'Title', secondaryButton: skip),
    ),
    'a light field in a dark app': (
      ThemeData.dark(),
      const SurveyFlowThemeData(
        inputStyles: SFInputStyles(decoration: lightFill),
      ),
      textStep,
    ),
    'a light field from a builder in a dark app': (
      ThemeData.dark(),
      SurveyFlowThemeData(
        inputStyles: SFInputStyles(decorationBuilder: (_, _) => lightFill),
      ),
      textStep,
    ),
    'a field of a light app theme in a dark survey': (
      filledTheme,
      const SurveyFlowThemeData(colors: dark),
      textStep,
    ),
  };
  for (final MapEntry(key: name, value: (theme, surveyTheme, step))
      in surfaces.entries) {
    testWidgets('text is readable on $name', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: SurveyFlow(
            initialSteps: [step],
            themeData: surveyTheme,
            onFinish: () {},
          ),
        ),
      );
      if (find.text('Hint').evaluate().isNotEmpty) {
        final hint = tester.widget<Text>(find.text('Hint'));
        expect(hint.style?.color, Colors.black.withValues(alpha: 0.5));
      }
      if (step is TextRequestStep) {
        await tester.enterText(find.byType(TextField), 'Ada');
        await tester.pumpAndSettle();
        // the guideline does not check the text in a field
        if (name.contains('field')) {
          final field = tester.widget<EditableText>(find.byType(EditableText));
          expect(field.style.color?.toARGB32(), Colors.black.toARGB32());
        }
      }

      await expectLater(tester, meetsGuideline(textContrastGuideline));
    });
  }

  testWidgets('text is black in a transparent survey in a light app', (
    tester,
  ) async {
    // the guideline cannot check text on a transparent background
    await pumpSurvey(
      tester,
      const [optionStep],
      themeData: const SurveyFlowThemeData(
        colors: SFColors(background: Colors.transparent),
      ),
    );

    final title = tester.widget<Text>(find.text('Title'));
    expect(title.style?.color?.toARGB32(), Colors.black.toARGB32());
  });

  testWidgets('text is readable in a modal survey with a Material 2 canvas', (
    tester,
  ) async {
    await pumpModalSurvey(tester, const [
      optionStep,
    ], theme: ThemeData(useMaterial3: false, canvasColor: Colors.black));

    // the default button color of Material 2 has less contrast
    final title = tester.widget<Text>(find.text('Title'));
    expect(title.style?.color?.toARGB32(), Colors.white.toARGB32());
  });

  testWidgets('the text color of a custom option style is used', (
    tester,
  ) async {
    await pumpSurvey(
      tester,
      const [MultiSelectStep(title: 'Colors', options: _options)],
      themeData: SurveyFlowThemeData(
        buttonStyles: SFButtonStyles(
          selectOption: OutlinedButton.styleFrom(
            foregroundColor: Colors.white,
            backgroundColor: Colors.indigo,
          ),
        ),
      ),
    );

    expect(tester.widget<Text>(find.text('Blue')).style!.color, Colors.white);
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
