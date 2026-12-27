import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:survey_flow/src/utils/platform.dart';
import 'package:survey_flow/survey_flow.dart';

/// A small progress indicator in the style of the platform.
class StepProgressIndicator extends StatelessWidget {
  const StepProgressIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    final double progressSize =
        SurveyFlowTheme.of(context).theme.textStyles.primaryButton.fontSize ??
        16.0;
    return SizedBox(
      width: progressSize,
      height: progressSize,
      child: usesCupertino
          ? CupertinoActivityIndicator(
              color: SurveyFlowTheme.of(context)
                  .theme
                  .colors
                  .progressIndicatorColor,
              radius: progressSize / 2,
            )
          : CircularProgressIndicator(
              strokeWidth: 2.0,
              color: SurveyFlowTheme.of(context)
                  .theme
                  .colors
                  .progressIndicatorColor,
            ),
    );
  }
}
