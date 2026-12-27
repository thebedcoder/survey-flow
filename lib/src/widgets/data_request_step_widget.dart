import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:survey_flow/src/utils/date_pattern.dart';
import 'package:survey_flow/src/utils/default_text_colors.dart';
import 'package:survey_flow/src/utils/fill_results.dart';
import 'package:survey_flow/src/widgets/components/step_layout.dart';
import 'package:survey_flow/src/widgets/components/survey_surface.dart';
import 'package:survey_flow/survey_flow.dart';

/// Shows a [SurveyRequestStep].
class DataRequestStepWidget extends StatefulWidget {
  const DataRequestStepWidget({
    super.key,
    required this.step,
    required this.onPressed,
  });

  /// The step to show.
  final SurveyRequestStep step;

  /// Called when the user presses a button.
  final ButtonPressedCallback onPressed;

  @override
  State<DataRequestStepWidget> createState() => _DataRequestStepWidgetState();
}

class _DataRequestStepWidgetState extends State<DataRequestStepWidget> {
  final TextEditingController _controller = TextEditingController();
  DateTime? _selectedDate;

  bool isLoading = false;

  SurveyRequestStep get step => widget.step;

  @override
  Widget build(BuildContext context) {
    return StepLayout(
      step: step,
      content: Padding(
        padding: const EdgeInsets.only(top: 24.0),
        child: MergeSemantics(
          child: Semantics(
            label: fillResults(context, step.title),
            child: GestureDetector(
              onTap: isDatePicker && !isLoading
                  ? () {
                      _showDatePicker(context);
                    }
                  : null,
              child: AbsorbPointer(
                absorbing: isDatePicker,
                child: SurveySurface.on(
                  context,
                  fill: fieldFill(context, _decoration(context)),
                  builder: (context) => TextField(
                    style: SurveyFlowTheme.of(context)
                        .theme
                        .textStyles
                        .textField,
                    enabled: !isLoading,
                    decoration: _decoration(context),
                    controller: _controller,
                    keyboardType: textInputType,
                    textAlign: SurveyFlowTheme.of(context)
                        .theme
                        .inputStyles
                        .textAlign,
                    onTapOutside: (_) {
                      FocusScope.of(context).unfocus();
                    },
                    onChanged: (_) {
                      setState(() {});
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      footer: StepButtons(
        stepValue: _controller.text,
        primaryButton: step.primaryButton,
        secondaryButton: step.secondaryButton,
        buttonsAlignment: step.buttonsAlignment,
        onPressed: _onPressed,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  InputDecoration _decoration(BuildContext context) {
    if (SurveyFlowTheme.of(context).theme.inputStyles.decorationBuilder !=
        null) {
      return SurveyFlowTheme.of(context)
          .theme
          .inputStyles
          .decorationBuilder!(context, step);
    }
    return SurveyFlowTheme.of(context).theme.inputStyles.decoration ??
        SFInputStyles.getDefaultInputDecoration(context, step);
  }

  Future<void> _onPressed(StepButton button, [StepResult? result]) async {
    if (isLoading) {
      return;
    }
    FocusScope.of(context).unfocus();

    setState(() {
      isLoading = true;
    });

    await widget.onPressed(
      button,
      StepResult(stepId: step.id ?? 'not defined', value: resultValue),
    );

    if (!mounted) {
      return;
    }
    setState(() {
      isLoading = false;
    });
  }

  void _select(DateTime date) {
    // the survey can close while the picker is open
    if (!mounted) {
      return;
    }
    setState(() {
      _selectedDate = date;
      _controller.text = DateFormat(datePatternOf(step)).format(date);
    });
  }

  Future<void> _showDatePicker(BuildContext context) async {
    final DateTime initialDate = _selectedDate ?? DateTime.now();
    _select(initialDate);

    DateTime? selected;
    if (step.type == RequestType.date) {
      selected = await showPlatformDatePicker(
        context,
        initialDate: initialDate,
        onDateTimeChanged: (date) => _select(DateUtils.dateOnly(date)),
      );
      if (selected != null) {
        selected = DateUtils.dateOnly(selected);
      }
    } else if (step.type == RequestType.time) {
      final TimeOfDay? time = await showPlatformTimePicker(
        context,
        initialDate: initialDate,
        onDateTimeChanged: _select,
      );
      if (time != null) {
        selected = DateTime(0, 0, 0, time.hour, time.minute);
      }
    } else if (step.type == RequestType.dateAndTime) {
      selected = await showPlatformDateAndTimePicker(
        context,
        initialDate: initialDate,
        onDateTimeChanged: _select,
      );
    }
    if (selected != null) {
      _select(selected);
    }
  }

  bool get isDatePicker => datePatternOf(step) != null;

  dynamic get resultValue {
    switch (step.type) {
      case RequestType.text:
      case RequestType.textMultiline:
      case RequestType.name:
      case RequestType.email:
        return _controller.text;
      case RequestType.numberInt:
        return int.tryParse(_controller.text);
      case RequestType.numberDouble:
        return double.tryParse(_controller.text);
      case RequestType.date:
      case RequestType.time:
      case RequestType.dateAndTime:
        return _selectedDate?.toIso8601String();
    }
  }

  TextInputType get textInputType {
    switch (step.type) {
      case RequestType.text:
        return TextInputType.text;
      case RequestType.textMultiline:
        return TextInputType.multiline;
      case RequestType.numberInt:
        return TextInputType.number;
      case RequestType.numberDouble:
        return const TextInputType.numberWithOptions(decimal: true);
      case RequestType.email:
        return TextInputType.emailAddress;
      case RequestType.name:
        return TextInputType.name;
      case RequestType.date:
      case RequestType.time:
      case RequestType.dateAndTime:
        return TextInputType.datetime;
    }
  }
}
