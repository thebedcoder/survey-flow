import 'package:material_ui/material_ui.dart';
import 'package:survey_flow/src/utils/default_text_colors.dart';
import 'package:survey_flow/survey_flow.dart';

/// Shows a [StepButton], and a progress indicator while its action runs.
class StepButtonWidget extends StatefulWidget {
  const StepButtonWidget({
    super.key,
    required this.stepButton,
    required this.onPressed,
    this.enabled = true,
    this.stepValue,
  });

  /// The button to show.
  final StepButton stepButton;

  /// Called when the user presses a button.
  final ButtonPressedCallback onPressed;

  /// The value that the predicate of the button checks.
  final String? stepValue;

  /// False to disable the control.
  final bool enabled;

  @override
  State<StepButtonWidget> createState() => _StepButtonWidgetState();
}

class _StepButtonWidgetState extends State<StepButtonWidget> {
  StepButton get stepButton => widget.stepButton;

  bool isLoading = false;

  bool get notEnabled {
    if (!widget.enabled || isLoading) {
      return true;
    } else if (stepButton.predicate != null) {
      return !stepButton.predicate!.matches(widget.stepValue);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    switch (stepButton.style) {
      case StepButtonStyle.elevated:
        return _elevated(context);
      case StepButtonStyle.outlined:
        return _outlined(context);
      case StepButtonStyle.text:
        return _text(context);
    }
  }

  Widget _elevated(BuildContext context) {
    return ElevatedButton(
      style: getStyle(context),
      onPressed: notEnabled ? null : _onPressed,
      child: isLoading ? _loading(context) : _title(context),
    );
  }

  Widget _outlined(BuildContext context) {
    return OutlinedButton(
      style: getStyle(context),
      onPressed: notEnabled ? null : _onPressed,
      child: isLoading ? _loading(context) : _title(context),
    );
  }

  Widget _text(BuildContext context) {
    return TextButton(
      style: getStyle(context),
      onPressed: notEnabled ? null : _onPressed,
      child: isLoading ? _loading(context) : _title(context),
    );
  }

  ButtonStyle getStyle(BuildContext context) {
    switch (stepButton.type) {
      case StepButtonType.primary:
        return SurveyFlowTheme.of(context).theme.buttonStyles.primary ??
            SFButtonStyles.getPrimaryDefault(context);
      case StepButtonType.secondary:
        return SurveyFlowTheme.of(context).theme.buttonStyles.secondary ??
            _secondaryDefault(context);
    }
  }

  ButtonStyle _secondaryDefault(BuildContext context) {
    final ButtonStyle style = SFButtonStyles.getSecondaryDefault(context);
    final Color? color = SurveyFlowTheme.of(context)
        .theme
        .textStyles
        .secondaryButton
        .color;
    // an elevated button has its own background, from the app theme
    if (stepButton.style != StepButtonStyle.elevated ||
        color is! DefaultTextColor) {
      return style;
    }
    final Color textColor = color.on(elevatedButtonBackground(context));
    return style.copyWith(
      foregroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled)
            ? textColor.withValues(alpha: 0.5)
            : textColor,
      ),
    );
  }

  Future<void> _onPressed() async {
    if (isLoading) {
      return;
    }
    setState(() {
      isLoading = true;
    });

    await widget.onPressed(stepButton);

    if (!mounted) {
      return;
    }
    setState(() {
      isLoading = false;
    });
  }

  Widget _loading(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(child: _title(context)),
        const SizedBox(width: 12.0),
        const StepProgressIndicator(),
      ],
    );
  }

  Widget _title(BuildContext context) {
    return Text(stepButton.text, textAlign: TextAlign.center);
  }
}
