import 'package:material_ui/material_ui.dart';
import 'package:survey_flow/src/widgets/components/step_layout.dart';
import 'package:survey_flow/survey_flow.dart';

/// Tells the developer that a step has no widget.
class UnknownStepWidget extends StatelessWidget {
  const UnknownStepWidget({
    super.key,
    required this.step,
    required this.onPressed,
  });

  /// The step to show.
  final SurveyStep step;

  /// Called when the user presses a button.
  final ButtonPressedCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return StepLayout(
      step: InformationStep(
        title: 'There is no predefined widget for ${step.runtimeType}',
        description: 'You can add custom widget handler by providing widgetHandler property to SurveyFlow',
        backgroundImage: step.backgroundImage,
      ),
      footer: StepButtonWidget(
        stepButton: const StepButton.skip(),
        onPressed: onPressed,
      ),
    );
  }
}
