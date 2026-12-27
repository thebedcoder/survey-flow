import 'package:material_ui/material_ui.dart';
import 'package:survey_flow/survey_flow.dart';

/// Shows the primary and secondary buttons of a step.
class StepButtons extends StatelessWidget {
  const StepButtons({
    super.key,
    required this.primaryButton,
    required this.onPressed,
    this.secondaryButton,
    this.stepValue,
    this.buttonsAlignment = ButtonsAlignment.vertical,
  });

  /// The main button.
  final StepButton primaryButton;

  /// An optional second button, for example to skip the step.
  final StepButton? secondaryButton;

  /// Called when the user presses a button.
  final ButtonPressedCallback onPressed;

  /// The value that the predicate of the button checks.
  final String? stepValue;

  /// The direction in which the buttons are put.
  final ButtonsAlignment buttonsAlignment;

  @override
  Widget build(BuildContext context) {
    switch (buttonsAlignment) {
      case ButtonsAlignment.vertical:
        return _vertical(context);
      case ButtonsAlignment.horizontal:
        return _horizontal(context);
    }
  }

  Widget _vertical(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buttonVertical(context, primaryButton),
        if (secondaryButton != null) ...[
          const SizedBox(height: 8.0),
          _buttonVertical(context, secondaryButton!),
        ],
      ],
    );
  }

  Widget _buttonVertical(BuildContext context, StepButton button) {
    final bool fullWidth =
        SurveyFlowTheme.of(context).theme.buttonStyles.buttonWidth ==
        SFButtonWidth.full;
    if (fullWidth) {
      return Row(
        children: [
          Expanded(
            child: StepButtonWidget(
              stepButton: button,
              onPressed: onPressed,
              stepValue: stepValue,
            ),
          ),
        ],
      );
    } else {
      return StepButtonWidget(
        stepButton: button,
        onPressed: onPressed,
        stepValue: stepValue,
      );
    }
  }

  Widget _horizontal(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (secondaryButton != null) ...[
          _buttonHorizontal(context, secondaryButton!),
          const SizedBox(width: 8.0),
        ],
        _buttonHorizontal(context, primaryButton),
      ],
    );
  }

  Widget _buttonHorizontal(BuildContext context, StepButton button) {
    final bool fullWidth =
        SurveyFlowTheme.of(context).theme.buttonStyles.buttonWidth ==
        SFButtonWidth.full;
    return Flexible(
      fit: fullWidth ? FlexFit.tight : FlexFit.loose,
      child: StepButtonWidget(
        stepButton: button,
        onPressed: onPressed,
        stepValue: stepValue,
      ),
    );
  }
}
