import 'package:flutter/foundation.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:survey_flow/survey_flow.dart';

import 'helpers.dart';

void main() {
  const apple = TargetPlatformVariant({
    TargetPlatform.iOS,
    TargetPlatform.macOS,
  });

  for (final type in [
    RequestType.date,
    RequestType.time,
    RequestType.dateAndTime,
  ]) {
    testWidgets('${type.name} uses the Cupertino picker', (tester) async {
      await pumpSurvey(tester, [DateRequestStep(title: 'When', type: type)]);

      await tester.tap(find.byType(TextField), warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(find.byType(CupertinoDatePicker), findsOneWidget);
    }, variant: apple);
  }

  testWidgets('the survey can close while the Cupertino picker is open', (
    tester,
  ) async {
    final showSurvey = ValueNotifier(true);
    addTearDown(showSurvey.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: ValueListenableBuilder(
          valueListenable: showSurvey,
          builder: (context, show, _) => show
              ? SurveyFlow(
                  initialSteps: const [DateRequestStep(title: 'When')],
                  onFinish: () {},
                )
              : const SizedBox(),
        ),
      ),
    );
    await tester.tap(find.byType(TextField), warnIfMissed: false);
    await tester.pumpAndSettle();

    showSurvey.value = false;
    await tester.pump();
    tester
        .widget<CupertinoDatePicker>(find.byType(CupertinoDatePicker))
        .onDateTimeChanged(DateTime(2020));

    expect(tester.takeException(), isNull);
  }, variant: apple);

  testWidgets('the progress indicator follows the platform', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: SurveyFlowTheme(
          theme: SurveyFlowThemeData(),
          child: StepProgressIndicator(),
        ),
      ),
    );

    final isApple = apple.values.contains(defaultTargetPlatform);
    expect(
      find.byType(CupertinoActivityIndicator),
      isApple ? findsOneWidget : findsNothing,
    );
    expect(
      find.byType(CircularProgressIndicator),
      isApple ? findsNothing : findsOneWidget,
    );
  }, variant: TargetPlatformVariant.all());
}
