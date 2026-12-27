import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:survey_flow/survey_flow.dart';

/// Records what a survey reports to the app.
class SurveyLog {
  /// The results of each `onSubmit` call.
  final List<List<StepResult>> submits = [];

  /// The number of `onFinish` calls.
  int finished = 0;
}

/// Shows [steps] in a full-screen [SurveyFlow].
Future<SurveyLog> pumpSurvey(
  WidgetTester tester,
  List<SurveyStep> steps, {
  List<SurveyStep> nextSteps = const [],
  Map<String, CustomActionCallback>? actionHandler,
  CustomWidgetBuilder? widgetHandler,
}) async {
  final log = SurveyLog();
  final queue = [nextSteps];
  await tester.pumpWidget(
    MaterialApp(
      home: SurveyFlow(
        initialSteps: steps,
        actionHandler: actionHandler,
        widgetHandler: widgetHandler,
        onSubmit: (results) async {
          log.submits.add(List.of(results));
          return queue.isEmpty ? const [] : queue.removeLast();
        },
        onFinish: () => log.finished++,
      ),
    ),
  );
  return log;
}

/// Opens [steps] in a modal survey from a button, and waits for the first
/// step.
Future<SurveyLog> pumpModalSurvey(
  WidgetTester tester,
  List<SurveyStep> steps,
) async {
  final log = SurveyLog();
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => showModalSurveyFlow(
            context: context,
            initialSteps: steps,
            onSubmit: (results) async {
              log.submits.add(List.of(results));
              return const [];
            },
            onFinish: () {
              log.finished++;
              Navigator.of(context).pop();
            },
          ),
          child: const Text('Open'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
  return log;
}

/// Taps [text] and waits for the survey to settle.
Future<void> tapText(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

/// True when the button with [text] can be pressed.
bool isEnabled(WidgetTester tester, String text) => tester
    .widget<ButtonStyleButton>(
      find.ancestor(
        of: find.text(text),
        matching: find.bySubtype<ButtonStyleButton>(),
      ),
    )
    .enabled;
