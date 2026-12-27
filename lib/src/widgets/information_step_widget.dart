import 'package:material_ui/material_ui.dart';
import 'package:survey_flow/src/widgets/components/step_layout.dart';
import 'package:survey_flow/survey_flow.dart';

/// Shows an [InformationStep].
class InformationStepWidget extends StatelessWidget {
  const InformationStepWidget({
    super.key,
    required this.step,
    required this.onPressed,
  });

  /// The step to show.
  final InformationStep step;

  /// Called when the user presses a button.
  final ButtonPressedCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return StepLayout(
      step: step,
      content: step.image == null
          ? null
          : Padding(
              padding: const EdgeInsets.only(top: 24.0),
              child: Center(child: StepImageWidget(image: step.image!)),
            ),
      footer: StepButtons(
        primaryButton: step.primaryButton,
        secondaryButton: step.secondaryButton,
        buttonsAlignment: step.buttonsAlignment,
        onPressed: onPressed,
      ),
    );
  }
}
