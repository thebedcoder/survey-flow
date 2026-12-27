import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:survey_flow/survey_flow.dart';

import 'helpers.dart';

const _first = TextRequestStep(
  id: 'first',
  title: 'First',
  secondaryButton: StepButton.skip(),
);
const _second = InformationStep(id: 'second', title: 'Second');
const _third = InformationStep(id: 'third', title: 'Third');

void main() {
  group('SurveyFlow', () {
    testWidgets('goes through the steps and finishes one time', (tester) async {
      final log = await pumpSurvey(tester, const [_first, _second]);

      await tapText(tester, 'Next');
      expect(find.text('Second'), findsOneWidget);
      expect(log.submits, isEmpty);

      await tapText(tester, 'Next');
      expect(log.submits, hasLength(1));
      expect(log.finished, 1);
    });

    testWidgets('skip keeps the step out of the results', (tester) async {
      final log = await pumpSurvey(tester, const [_first, _second]);

      await tapText(tester, 'Skip');
      await tapText(tester, 'Next');

      expect(log.submits.single, isEmpty);
    });

    testWidgets('shows the steps that onSubmit returns', (tester) async {
      final log = await pumpSurvey(
        tester,
        const [_second],
        nextSteps: const [_third],
      );

      await tapText(tester, 'Next');
      expect(find.text('Third'), findsOneWidget);
      expect(log.finished, 0);

      await tapText(tester, 'Next');
      expect(log.finished, 1);
    });

    testWidgets('a navigation condition selects the next step', (tester) async {
      await pumpSurvey(tester, const [
        SingleSelectStep(
          title: 'Start',
          options: [
            SelectOption(
              text: 'Jump',
              value: 1,
              navigationConditions: [
                ButtonNavigationCondition.nextStep('third'),
              ],
            ),
          ],
        ),
        _second,
        _third,
      ]);

      await tapText(tester, 'Jump');

      expect(find.text('Third'), findsOneWidget);
      expect(find.text('Second'), findsNothing);
    });

    testWidgets('a custom action decides what occurs next', (tester) async {
      final values = <Object?>[];
      await pumpSurvey(
        tester,
        const [
          TextRequestStep(
            title: 'Start',
            primaryButton: StepButton(action: 'save', text: 'Save'),
          ),
          _second,
        ],
        actionHandler: {
          'save': ([result]) async {
            values.add(result?.value);
            return StepActions.next;
          },
        },
      );

      await tester.enterText(find.byType(TextField), 'Ada');
      await tapText(tester, 'Save');

      expect(values, ['Ada']);
      expect(find.text('Second'), findsOneWidget);
    });

    testWidgets('widgetHandler replaces the widget of a step', (tester) async {
      await pumpSurvey(tester, const [
        _second,
      ], widgetHandler: (context, step, onPressed) => const Text('Custom'));

      expect(find.text('Custom'), findsOneWidget);
      expect(find.text('Second'), findsNothing);
    });
  });

  group('showModalSurveyFlow', () {
    testWidgets('goes through the steps and closes', (tester) async {
      final log = await pumpModalSurvey(tester, const [_first, _second]);
      expect(find.text('First'), findsOneWidget);

      await tapText(tester, 'Next');
      expect(find.text('First'), findsNothing);
      expect(find.text('Second'), findsOneWidget);

      await tapText(tester, 'Next');
      expect(log.finished, 1);
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.text('Open').hitTestable(), findsOneWidget);
    });

    testWidgets('back closes the survey and does not finish it', (
      tester,
    ) async {
      final log = await pumpModalSurvey(tester, const [_first, _second]);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.byType(BottomSheet), findsNothing);
      expect(find.text('Open').hitTestable(), findsOneWidget);
      expect(log.finished, 0);
      expect(log.submits, isEmpty);
    });
  });

  test('SurveyStepConverter reads known and unknown steps', () {
    const converter = SurveyStepConverter();

    final step = converter.fromJson(const {
      'stepType': 'multiSelect',
      'title': 'Colors',
      'options': [
        {'text': 'Red', 'value': 'red'},
      ],
    }) as MultiSelectStep;
    expect(step.options.single.value, 'red');

    expect(
      converter.fromJson(const {'stepType': 'new', 'title': 'New'}),
      isA<UnknownStep>(),
    );
  });
}
