import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:survey_flow/survey_flow.dart';

const _close = StepButton(action: 'close', text: 'Close');

void main() {
  const steps = <String, SurveyStep>{
    'information': InformationStep(title: 'Step', primaryButton: _close),
    'single select': SingleSelectStep(
      title: 'Step',
      options: [SelectOption(text: 'Close', value: 1, action: 'close')],
    ),
    'multi select': MultiSelectStep(
      title: 'Step',
      options: [SelectOption(text: 'Red', value: 'red')],
      primaryButton: _close,
    ),
    'text': TextRequestStep(title: 'Step', primaryButton: _close),
  };

  for (final MapEntry(key: name, value: step) in steps.entries) {
    testWidgets('$name step can be closed in a custom action', (tester) async {
      final gate = Completer<String>();
      var finished = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: SurveyFlow(
            initialSteps: [step],
            actionHandler: {'close': ([result]) => gate.future},
            onFinish: () => finished++,
          ),
        ),
      );
      await tester.tap(find.text('Close'));
      await tester.pump();

      await tester.pumpWidget(const SizedBox());
      gate.complete(StepActions.next);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(finished, 0);
    });
  }

  testWidgets('a survey can be closed while it submits', (tester) async {
    final gate = Completer<List<SurveyStep>>();
    await tester.pumpWidget(
      MaterialApp(
        home: SurveyFlow(
          initialSteps: const [InformationStep(title: 'Step')],
          onSubmit: (_) => gate.future,
          onFinish: () => fail('the survey is closed'),
        ),
      ),
    );
    await tester.tap(find.text('Next'));
    await tester.pump();

    await tester.pumpWidget(const SizedBox());
    gate.complete(const []);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  for (final modal in [false, true]) {
    testWidgets('a custom action can pop the survey, modal: $modal', (
      tester,
    ) async {
      var submitted = 0;
      var finished = 0;
      late BuildContext host;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              host = context;
              return const Text('Home');
            },
          ),
        ),
      );
      const steps = [InformationStep(title: 'Step', primaryButton: _close)];
      Future<String> close([StepResult? result]) async {
        Navigator.of(host).pop();
        return StepActions.next;
      }

      Future<List<SurveyStep>> submit(List<StepResult> results) async {
        submitted++;
        return const [];
      }

      if (modal) {
        showModalSurveyFlow(
          context: host,
          initialSteps: steps,
          actionHandler: {'close': close},
          onSubmit: submit,
          onFinish: () => finished++,
        );
      } else {
        Navigator.of(host).push(
          MaterialPageRoute<void>(
            builder: (_) => SurveyFlow(
              initialSteps: steps,
              actionHandler: {'close': close},
              onSubmit: submit,
              onFinish: () => finished++,
            ),
          ),
        );
      }
      await tester.pumpAndSettle();
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Step'), findsNothing);
      expect(submitted, 0);
      expect(finished, 0);
    });
  }
}
