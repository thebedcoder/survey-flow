import 'package:material_ui/material_ui.dart';
import 'package:survey_flow/src/widgets/components/step_layout.dart';
import 'package:survey_flow/survey_flow.dart';

/// Shows a [MultiSelectStep].
class MultiSelectStepWidget extends StatefulWidget {
  const MultiSelectStepWidget({
    super.key,
    required this.step,
    required this.onPressed,
  });

  /// The step to show.
  final MultiSelectStep step;

  /// Called when the user presses a button.
  final ButtonPressedCallback onPressed;

  @override
  State<MultiSelectStepWidget> createState() => _MultiSelectStepWidgetState();
}

class _MultiSelectStepWidgetState extends State<MultiSelectStepWidget> {
  bool isLoading = false;
  final List<SelectOption> _selected = [];

  MultiSelectStep get step => widget.step;

  bool get minimumItemsSelected =>
      step.minimumAmountOfOptionsSelected == null ||
      _selected.length >= step.minimumAmountOfOptionsSelected!;

  bool get maximumItemsSelected =>
      step.maximumAmountOfOptionsSelected != null &&
      _selected.length == step.maximumAmountOfOptionsSelected!;

  @override
  Widget build(BuildContext context) {
    return StepLayout(
      step: step,
      options: _options(context),
      footer: _button(context),
    );
  }

  Future<void> _onPressed(StepButton button, [StepResult? result]) async {
    if (isLoading) {
      return;
    }
    setState(() {
      isLoading = true;
    });

    await widget.onPressed(
      button,
      StepResult(stepId: step.id ?? 'not defined', value: _selected),
    );

    if (!mounted) {
      return;
    }
    setState(() {
      isLoading = false;
    });
  }

  Widget _options(BuildContext context) {
    return ListView.separated(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: step.options.length,
      itemBuilder: (BuildContext context, int index) {
        return SelectionOptionWidget.multi(
          option: step.options[index],
          loading: isLoading,
          enabled: !maximumItemsSelected,
          selected: _selected.contains(step.options[index]),
          onSelected: (SelectOption option) async {
            setState(() {
              if (_selected.contains(option)) {
                _selected.remove(option);
              } else {
                _selected.add(option);
              }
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

  Widget _button(BuildContext context) {
    final bool fullWidth =
        SurveyFlowTheme.of(context).theme.buttonStyles.buttonWidth ==
        SFButtonWidth.full;
    if (fullWidth) {
      return Row(
        children: [
          Expanded(
            child: StepButtonWidget(
              stepButton: step.primaryButton,
              enabled: minimumItemsSelected,
              onPressed: _onPressed,
            ),
          ),
        ],
      );
    } else {
      return StepButtonWidget(
        stepButton: step.primaryButton,
        enabled: minimumItemsSelected,
        onPressed: _onPressed,
      );
    }
  }
}
