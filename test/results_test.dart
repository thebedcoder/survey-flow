import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:survey_flow/survey_flow.dart';

import 'helpers.dart';

const _worry = TextRequestStep(id: 'worry', title: 'What worries you?');

void main() {
  const followUp = InformationStep(
    title: 'Are you still worried about {worry}?',
    description: 'Not known: {other}',
  );

  testWidgets('a step shows the result of an earlier step', (tester) async {
    await pumpSurvey(tester, const [_worry, followUp]);

    await tester.enterText(find.byType(TextField), 'exams');
    await tapText(tester, 'Next');

    expect(find.text('Are you still worried about exams?'), findsOneWidget);
    expect(find.text('Not known: {other}'), findsOneWidget);
  });

  testWidgets('a modal step shows the result of an earlier step', (
    tester,
  ) async {
    await pumpModalSurvey(tester, const [_worry, followUp]);

    await tester.enterText(find.byType(TextField), 'exams');
    await tapText(tester, 'Next');

    expect(find.text('Are you still worried about exams?'), findsOneWidget);
  });

  testWidgets('a custom step reads the results', (tester) async {
    await pumpSurvey(
      tester,
      const [_worry, InformationStep(id: 'custom', title: 'Custom')],
      widgetHandler: (context, step, onPressed) => step.id == 'custom'
          ? Text('Value: ${SurveyResults.of(context).valueOf('worry')}')
          : null,
    );

    await tester.enterText(find.byType(TextField), 'exams');
    await tapText(tester, 'Next');

    expect(find.text('Value: exams'), findsOneWidget);
  });

  testWidgets('options and dates are shown as the user saw them', (
    tester,
  ) async {
    await pumpSurvey(tester, const [
      SingleSelectStep(
        id: 'color',
        title: 'Color',
        options: [SelectOption(text: 'Dark blue', value: 'option_1')],
      ),
      DateRequestStep(id: 'day', title: 'Day', dateFormat: 'yyyy'),
      InformationStep(title: '{color}, {day}'),
    ]);

    await tapText(tester, 'Dark blue');
    await tester.tap(find.byType(TextField), warnIfMissed: false);
    await tester.pumpAndSettle();
    await tapText(tester, 'OK');
    await tapText(tester, 'Next');

    expect(find.text('Dark blue, ${DateTime.now().year}'), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  test('a time is shown in the default format', () {
    final results = SurveyResults(
      results: [
        StepResult(
          stepId: 'time',
          value: DateTime(0, 0, 0, 9, 5).toIso8601String(),
        ),
      ],
      steps: const [
        DateRequestStep(id: 'time', title: 'Time', type: RequestType.time),
      ],
      child: const SizedBox(),
    );

    expect(results.fill('At {time}'), 'At 09:05');
  });

  test('the newest result wins, and options are joined', () {
    final results = SurveyResults(
      results: const [
        StepResult(stepId: 'age', value: 1),
        StepResult(stepId: 'age', value: 2),
        StepResult(
          stepId: 'colors',
          value: [
            SelectOption(text: 'Red', value: 'r'),
            SelectOption(text: 'Blue', value: 'b'),
          ],
        ),
      ],
      child: const SizedBox(),
    );

    expect(results.fill('{age}: {colors} {none}'), '2: Red, Blue {none}');
  });
}
