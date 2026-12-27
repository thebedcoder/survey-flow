import 'package:material_ui/material_ui.dart';
import 'package:survey_flow/src/utils/default_accent_color.dart';
import 'package:survey_flow/survey_flow.dart';

/// Shows one option of a select step.
class SelectionOptionWidget extends StatelessWidget {
  const SelectionOptionWidget({
    super.key,
    required this.option,
    required this.onSelected,
    this.selected = false,
    this.loading = false,
    this.multi = false,
    this.enabled = true,
  });

  /// An option of a step in which the user can select more than one option.
  const SelectionOptionWidget.multi({
    super.key,
    required this.option,
    required this.onSelected,
    this.selected = false,
    this.loading = false,
    this.enabled = true,
  }) : multi = true;

  /// The option to show.
  final SelectOption option;

  /// Called when the user taps the option.
  final Function(SelectOption option) onSelected;

  /// True when the option is selected.
  final bool selected;

  /// True while the survey handles a tap. The option is then disabled.
  final bool loading;

  /// True when the user can select more than one option.
  final bool multi;

  /// False to disable the control.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        selected: selected,
        inMutuallyExclusiveGroup: multi ? null : true,
        child: OutlinedButton(
          style:
              SurveyFlowTheme.of(context).theme.buttonStyles.selectOption ??
              SFButtonStyles.getSelectOptionDefault(context).copyWith(
                backgroundColor: WidgetStateProperty.all(
                  _getBackgroundColor(context),
                ),
              ),
          onPressed: (!enabled && !selected) || loading
              ? null
              : () {
                  onSelected(option);
                },
          child: loading && selected && !multi
              ? _loading(context)
              : _title(context),
        ),
      ),
    );
  }

  Widget _loading(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Expanded(child: _title(context)),
        const SizedBox(width: 12.0),
        const StepProgressIndicator(),
      ],
    );
  }

  Widget _title(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          option.text,
          textAlign: TextAlign.center,
          style: _getTitleStyle(context),
        ),
        if (option.description?.isNotEmpty == true)
          Padding(
            padding: const EdgeInsets.only(top: 4.0),
            child: Text(
              option.description!,
              textAlign: TextAlign.center,
              style: _getDescriptionStyle(context),
            ),
          ),
      ],
    );
  }

  Color _getSelectedColor(BuildContext context) {
    return SurveyFlowTheme.of(context).theme.colors.optionSelected ??
        defaultAccentColor(context);
  }

  Color? _getBackgroundColor(BuildContext context) {
    if (!enabled && !selected) {
      return SurveyFlowTheme.of(context).theme.colors.option
          ?.withValues(alpha: 0.5);
    } else if (selected) {
      return _getSelectedColor(context);
    }
    return SurveyFlowTheme.of(context).theme.colors.option;
  }

  TextStyle _getTitleStyle(BuildContext context) {
    if (!enabled && !selected) {
      return SurveyFlowTheme.of(context).theme.textStyles.option.copyWith(
        color: SurveyFlowTheme.of(context).theme.textStyles.option.color
            ?.withValues(alpha: 0.5),
      );
    } else if (selected) {
      return SurveyFlowTheme.of(context).theme.textStyles.optionSelected;
    }
    return SurveyFlowTheme.of(context).theme.textStyles.option;
  }

  TextStyle _getDescriptionStyle(BuildContext context) {
    if (!enabled && !selected) {
      return SurveyFlowTheme.of(context).theme.textStyles.optionDescription
          .copyWith(
            color: SurveyFlowTheme.of(context)
                .theme
                .textStyles
                .optionDescription
                .color
                ?.withValues(alpha: 0.5),
          );
    } else if (selected) {
      return SurveyFlowTheme.of(context)
          .theme
          .textStyles
          .optionSelectedDescription;
    }
    return SurveyFlowTheme.of(context).theme.textStyles.optionDescription;
  }
}
