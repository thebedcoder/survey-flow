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
  SurveyFlowThemeData themeData = const SurveyFlowThemeData(),
  ThemeData? theme,
}) async {
  final log = SurveyLog();
  final queue = [nextSteps];
  await tester.pumpWidget(
    MaterialApp(
      theme: theme,
      home: SurveyFlow(
        initialSteps: steps,
        actionHandler: actionHandler,
        widgetHandler: widgetHandler,
        themeData: themeData,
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
  List<SurveyStep> steps, {
  ThemeData? theme,
}) async {
  final log = SurveyLog();
  await tester.pumpWidget(
    MaterialApp(
      theme: theme,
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

/// Shows the survey on a screen of [size] until the end of the test.
void setScreen(WidgetTester tester, Size size, {double textScale = 1}) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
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
