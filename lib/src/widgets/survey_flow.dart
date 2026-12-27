import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:survey_flow/src/utils/default_text_colors.dart';
import 'package:survey_flow/src/utils/reduce_motion.dart';
import 'package:survey_flow/survey_flow.dart';

/// Shows a full-screen survey.
class SurveyFlow extends StatefulWidget {
  const SurveyFlow({
    super.key,
    required this.initialSteps,
    required this.onFinish,
    this.actionHandler,
    this.onSubmit,
    this.themeData = const SurveyFlowThemeData(),
    this.backgroundImage,
    this.widgetHandler,
  });

  /// The steps at the start of the survey.
  final List<SurveyStep> initialSteps;

  /// Handles the custom actions of buttons, by [StepButton.action].
  final Map<String, CustomActionCallback>? actionHandler;

  /// Builds your own widgets for steps.
  final CustomWidgetBuilder? widgetHandler;

  /// if onSubmit returns empty list - onFinish will be called right after onSubmit is finished
  /// else returned steps would be added to the queue
  final Future<List<SurveyStep>> Function(List<StepResult> results)? onSubmit;

  /// Called after the last step, when there are no more steps.
  final VoidCallback onFinish;

  /// The look of the survey.
  final SurveyFlowThemeData themeData;

  /// Shown behind all steps.
  final StepImage? backgroundImage;

  @override
  State<SurveyFlow> createState() => _SurveyFlowState();
}

class _SurveyFlowState extends State<SurveyFlow> {
  final PageController _controller = PageController();
  List<SurveyStep> steps = [];
  List<StepResult> results = [];
  ModalRoute<Object?>? _route;

  // a route that is popped stays mounted until its transition ends
  bool get _isClosed => !mounted || _route?.isActive == false;

  @override
  void initState() {
    super.initState();

    steps.addAll(widget.initialSteps);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    _route = ModalRoute.of(context);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SurveyFlowTheme(
      theme: withDefaultTextColors(
        widget.themeData,
        // a transparent survey shows what is behind it, usually the page
        background: Color.alphaBlend(
          widget.themeData.colors.background ?? Colors.transparent,
          Color.alphaBlend(
            Theme.of(context).scaffoldBackgroundColor,
            Theme.of(context).colorScheme.surface,
          ),
        ),
      ),
      child: Builder(
        builder: (context) {
          return Scaffold(
            backgroundColor: SurveyFlowTheme.of(context)
                .theme
                .colors
                .background,
            body: Stack(
              children: [
                if (widget.backgroundImage != null)
                  BackgroundStepImage(image: widget.backgroundImage!),
                PageView.builder(
                  controller: _controller,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: steps.length,
                  itemBuilder: (BuildContext context, int index) {
                    return SurveyResults(
                      results: results,
                      steps: steps,
                      child: Builder(
                        builder: (context) => _mapStep(context, steps[index]),
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _mapStep(BuildContext context, SurveyStep step) {
    if (widget.widgetHandler != null) {
      final Widget? customWidget = widget.widgetHandler!(
        context,
        step,
        _handleOnPressed,
      );
      if (customWidget != null) {
        return customWidget;
      }
    }
    switch (step.runtimeType) {
      case InformationStep:
        return InformationStepWidget(
          step: step as InformationStep,
          onPressed: _handleOnPressed,
        );
      case SingleSelectStep:
        return SingleSelectStepWidget(
          step: step as SingleSelectStep,
          onSelected: _handleOnPressed,
        );
      case MultiSelectStep:
        return MultiSelectStepWidget(
          step: step as MultiSelectStep,
          onPressed: _handleOnPressed,
        );
      case NumberRequestStep:
      case TextRequestStep:
      case DateRequestStep:
      case SurveyRequestStep:
        return DataRequestStepWidget(
          step: step as SurveyRequestStep,
          onPressed: _handleOnPressed,
        );
      default:
        return UnknownStepWidget(step: step, onPressed: _handleOnPressed);
    }
  }

  Future<void> _handleOnPressed(StepButton button, [StepResult? result]) async {
    String action = button.action;
    // handle custom actions
    if (widget.actionHandler?.containsKey(action) == true) {
      action = await widget.actionHandler![action]!(result);
    }
    if (_isClosed) {
      return;
    }
    if (result != null && action != StepActions.skip) {
      setState(() => results.add(result));
    }
    if (action == StepActions.submit ||
        _controller.page?.toInt() == steps.length - 1) {
      bool shouldFinish = true;
      // last page, so we need to submit
      if (widget.onSubmit != null) {
        final List<SurveyStep> newSteps = await widget.onSubmit!(results);
        if (_isClosed) {
          return;
        }
        shouldFinish = newSteps.isEmpty;
        setState(() {
          steps.addAll(newSteps);
        });
      }
      if (shouldFinish) {
        widget.onFinish();
        return;
      }
    }
    if (button.navigationConditions?.isNotEmpty == true) {
      final String? nextStepId = button.navigationConditions!.evaluate(
        result?.value,
      );
      if (nextStepId?.isNotEmpty == true) {
        final int nextStepIndex = steps.indexWhere(
          (SurveyStep step) => step.id == nextStepId,
        );
        if (nextStepIndex > -1) {
          _showPage(nextStepIndex);
          return;
        }
      }
    }
    switch (action) {
      case StepActions.submit:
      case StepActions.next:
      case StepActions.skip:
        _showPage(_controller.page!.toInt() + 1);
        return;
    }
  }

  void _showPage(int index) {
    if (reducesMotion(context)) {
      _controller.jumpToPage(index);
      return;
    }
    // go to the page before it, so that a long jump slides only one page
    _controller.jumpToPage(max(index - 1, 0));
    _controller.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeIn,
    );
  }
}
