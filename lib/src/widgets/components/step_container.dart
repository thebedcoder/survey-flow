import 'package:material_ui/material_ui.dart';
import 'package:survey_flow/survey_flow.dart';

/// Adds the background image and the padding of a step. Use it for your own steps.
class StepContainer extends StatelessWidget {
  const StepContainer({super.key, required this.step, required this.child});

  /// The step to show.
  final SurveyStep step;

  /// The content of the step.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bool isModal = SurveyFlowTheme.of(context).theme.isModal;
    return Stack(
      children: [
        if (step.backgroundImage != null)
          BackgroundStepImage(image: step.backgroundImage!),
        if (isModal) _modal(context) else _fullScreen(context),
      ],
    );
  }

  Widget _fullScreen(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: SurveyFlowTheme.of(context)
                  .theme
                  .dimens
                  .verticalPadding,
              horizontal: SurveyFlowTheme.of(context)
                  .theme
                  .dimens
                  .horizontalPadding,
            ),
            child: child,
          ),
        ),
      ),
    );
  }

  Widget _modal(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: SurveyFlowTheme.of(context).theme.dimens.verticalPadding,
          horizontal: SurveyFlowTheme.of(context)
              .theme
              .dimens
              .horizontalPadding,
        ),
        child: child,
      ),
    );
  }
}
