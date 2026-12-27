import 'package:material_ui/material_ui.dart';
import 'package:survey_flow/src/widgets/components/step_layout.dart';
import 'package:survey_flow/survey_flow.dart';

/// Shows a [SingleSelectStep].
class SingleSelectStepWidget extends StatefulWidget {
  const SingleSelectStepWidget({
    super.key,
    required this.step,
    required this.onSelected,
  });

  /// The step to show.
  final SingleSelectStep step;

  /// Called when the user selects an option.
  final ButtonPressedCallback onSelected;

  @override
  State<SingleSelectStepWidget> createState() => _SingleSelectStepWidgetState();
}

class _SingleSelectStepWidgetState extends State<SingleSelectStepWidget> {
  bool isLoading = false;
  SelectOption? _selected;

  SingleSelectStep get step => widget.step;

  @override
  Widget build(BuildContext context) {
    return StepLayout(step: step, options: _options(context));
  }

  Widget _options(BuildContext context) {
    return ListView.separated(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: step.options.length,
      itemBuilder: (BuildContext context, int index) {
        return SelectionOptionWidget(
          option: step.options[index],
          loading: isLoading,
          selected: _selected == step.options[index],
          onSelected: (SelectOption option) async {
            if (isLoading) {
              return;
            }
            setState(() {
              isLoading = true;
              _selected = option;
            });

            await widget.onSelected(
              option,
              StepResult(stepId: step.id ?? 'not defined', value: option.value),
            );

            if (!mounted) {
              return;
            }
            setState(() {
              isLoading = false;
            });
          },
        );
      },
      separatorBuilder: (BuildContext context, int index) {
        return SizedBox(
          height: SurveyFlowTheme.of(context).theme.dimens.optionItemsMargin,
        );
      },
    );
  }
}
