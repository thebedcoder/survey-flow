import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:survey_flow/survey_flow.dart';

import 'helpers.dart';

const _options = [
  SelectOption(text: 'Red', value: 'red'),
  SelectOption(text: 'Green', value: 'green'),
  SelectOption(text: 'Blue', value: 'blue'),
];

void main() {
  testWidgets('information step shows its text and both buttons', (
    tester,
  ) async {
    await pumpSurvey(tester, const [
      InformationStep(
        title: 'Hello',
        description: 'Some text',
        secondaryButton: StepButton.skip(),
      ),
    ]);

    expect(find.text('Hello'), findsOneWidget);
    expect(find.text('Some text'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
  });

  testWidgets('single select step submits the value of the option', (
    tester,
  ) async {
    final log = await pumpSurvey(tester, const [
      SingleSelectStep(id: 'color', title: 'Color', options: _options),
    ]);

    await tapText(tester, 'Green');

    expect(log.submits.single.single.stepId, 'color');
    expect(log.submits.single.single.value, 'green');
    expect(log.finished, 1);
  });

  group('multi select step', () {
    const step = MultiSelectStep(
      id: 'colors',
      title: 'Colors',
      options: _options,
      minimumAmountOfOptionsSelected: 1,
      maximumAmountOfOptionsSelected: 2,
    );

    testWidgets('needs the minimum number of options', (tester) async {
      await pumpSurvey(tester, const [step]);
      expect(isEnabled(tester, 'Next'), isFalse);

      await tapText(tester, 'Red');
      expect(isEnabled(tester, 'Next'), isTrue);

      await tapText(tester, 'Red');
      expect(isEnabled(tester, 'Next'), isFalse);
    });

    testWidgets('stops at the maximum number of options', (tester) async {
      await pumpSurvey(tester, const [step]);

      await tapText(tester, 'Red');
      await tapText(tester, 'Green');

      expect(isEnabled(tester, 'Blue'), isFalse);
      expect(isEnabled(tester, 'Red'), isTrue);
    });

    testWidgets('submits the selected options', (tester) async {
      final log = await pumpSurvey(tester, const [step]);

      await tapText(tester, 'Red');
      await tapText(tester, 'Blue');
      await tapText(tester, 'Next');

      final value = log.submits.single.single.value as List<SelectOption>;
      expect(value.map((option) => option.value), ['red', 'blue']);
    });
  });

  testWidgets('text step submits the text', (tester) async {
    final log = await pumpSurvey(tester, const [
      TextRequestStep(id: 'name', title: 'Name'),
    ]);

    await tester.enterText(find.byType(TextField), 'Ada');
    await tapText(tester, 'Next');

    expect(log.submits.single.single.value, 'Ada');
  });

  testWidgets('number step obeys its predicate and submits a number', (
    tester,
  ) async {
    final log = await pumpSurvey(tester, const [
      NumberRequestStep(
        id: 'age',
        title: 'Age',
        primaryButton: StepButton.next(predicate: ButtonPredicate.moreThan(18)),
      ),
    ]);

    await tester.enterText(find.byType(TextField), '18');
    await tester.pump();
    expect(isEnabled(tester, 'Next'), isFalse);

    await tester.enterText(find.byType(TextField), '19');
    await tester.pump();
    await tapText(tester, 'Next');

    expect(log.submits.single.single.value, 19);
  });

  group('date step', () {
    final today = DateUtils.dateOnly(DateTime.now()).toIso8601String();

    testWidgets('submits the date from the Material picker', (tester) async {
      final log = await pumpSurvey(tester, const [
        DateRequestStep(id: 'day', title: 'Day'),
      ]);

      await tester.tap(find.byType(TextField), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.byType(DatePickerDialog), findsOneWidget);
      await tapText(tester, 'OK');
      await tapText(tester, 'Next');

      expect(log.submits.single.single.value, today);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('shows the time picker for a time', (tester) async {
      await pumpSurvey(tester, const [
        DateRequestStep(title: 'Time', type: RequestType.time),
      ]);

      await tester.tap(find.byType(TextField), warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(find.byType(TimePickerDialog), findsOneWidget);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('asks for the date, then for the time', (tester) async {
      final log = await pumpSurvey(tester, const [
        DateRequestStep(title: 'Meeting', type: RequestType.dateAndTime),
      ]);

      await tester.tap(find.byType(TextField), warnIfMissed: false);
      await tester.pumpAndSettle();
      await tapText(tester, 'OK');
      expect(find.byType(TimePickerDialog), findsOneWidget);
      await tapText(tester, 'OK');
      await tapText(tester, 'Next');

      expect(log.submits.single.single.value, today);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));
  });

  testWidgets('a request step with a date type opens the picker', (
    tester,
  ) async {
    await pumpSurvey(tester, const [
      SurveyRequestStep(title: 'Day', type: RequestType.date),
    ]);

    await tester.tap(find.byType(TextField), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.byType(DatePickerDialog), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('ImagePosition.fill fills the step', (tester) async {
    await pumpSurvey(tester, const [
      InformationStep(
        title: 'Hello',
        backgroundImage: StepImage.image(
          'missing.png',
          source: StepImageSource.local,
          position: ImagePosition.fill(),
        ),
      ),
    ]);

    expect(tester.getSize(find.byType(StepImageWidget)), const Size(800, 600));
    expect(tester.takeException(), isNotNull); // the asset does not exist
  });

  testWidgets('unknown step can be skipped', (tester) async {
    final log = await pumpSurvey(tester, const [UnknownStep(title: 'New')]);

    expect(find.textContaining('no predefined widget'), findsOneWidget);
    await tapText(tester, 'Skip');

    expect(log.finished, 1);
  });
}
