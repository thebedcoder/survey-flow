import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:survey_flow/survey_flow.dart';

import 'helpers.dart';

final _options = [
  for (var i = 1; i <= 30; i++) SelectOption(text: 'Option $i', value: i),
];

void main() {
  final steps = <String, SurveyStep>{
    'multi select': MultiSelectStep(title: 'Many', options: _options),
    'single select': SingleSelectStep(title: 'Many', options: _options),
  };

  for (final MapEntry(key: name, value: step) in steps.entries) {
    for (final modal in [false, true]) {
      testWidgets('$name with many options scrolls, modal: $modal', (
        tester,
      ) async {
        setScreen(tester, const Size(320, 568));

        final log = modal
            ? await pumpModalSurvey(tester, [step])
            : await pumpSurvey(tester, [step]);
        expect(tester.takeException(), isNull);

        await tester.ensureVisible(find.text('Option 30'));
        await tapText(tester, 'Option 30');
        if (step is MultiSelectStep) {
          await tapText(tester, 'Next');
        }

        expect(log.finished, 1);
      });
    }
  }

  testWidgets('a tall modal stays below the status bar', (tester) async {
    setScreen(tester, const Size(402, 874));
    tester.view.padding = const FakeViewPadding(top: 62);
    tester.view.viewPadding = const FakeViewPadding(top: 62);

    await pumpModalSurvey(tester, [steps['multi select']!]);

    expect(
      tester.getTopLeft(find.byType(BottomSheet)).dy,
      greaterThanOrEqualTo(62),
    );
    expect(tester.getTopLeft(find.text('Many')).dy, greaterThan(62));
  });

  group('the keyboard covers a part of a text step:', () {
    const step = TextRequestStep(
      title: 'A question that needs more than one line on a small screen',
      secondaryButton: StepButton.skip(text: 'I do not want to answer this'),
    );
    const screens = [
      (size: Size(320, 568), keyboard: 253.0, textScale: 2.0),
      (size: Size(844, 390), keyboard: 200.0, textScale: 2.0),
      (size: Size(568, 320), keyboard: 200.0, textScale: 1.0),
    ];

    for (final (:size, :keyboard, :textScale) in screens) {
      for (final modal in [false, true]) {
        testWidgets('$size at $textScale, modal: $modal', (tester) async {
          setScreen(tester, size, textScale: textScale);
          final log = modal
              ? await pumpModalSurvey(tester, const [step])
              : await pumpSurvey(tester, const [step]);

          await tester.showKeyboard(find.byType(TextField));
          tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          // the field keeps the focus when the layout changes
          expect(tester.testTextInput.isVisible, isTrue);
          tester.testTextInput.enterText('Ada');
          await tester.pump();
          await tester.ensureVisible(find.text('Next'));
          await tapText(tester, 'Next');
          expect(log.submits.single.single.value, 'Ada');
        });
      }
    }
  });

  testWidgets('a short step keeps its text in the center', (tester) async {
    await pumpSurvey(tester, const [InformationStep(title: 'Hello')]);

    final button = tester.getRect(find.byType(ElevatedButton));
    final title = tester.getCenter(find.text('Hello'));
    expect(title.dy, closeTo(button.top / 2, 24));
    expect(title.dx, 400);
  });
}
