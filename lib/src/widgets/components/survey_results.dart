import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:survey_flow/src/utils/date_pattern.dart';
import 'package:survey_flow/survey_flow.dart';

/// Gives the steps of a survey the results of the steps before them.
///
/// `SurveyFlow` and `showModalSurveyFlow` put this widget above each step. Use
/// [SurveyResults.of] in a custom step to read a result:
///
/// ```dart
/// final worry = SurveyResults.of(context).valueOf('worry');
/// ```
class SurveyResults extends InheritedWidget {
  /// Makes [results] available to [child].
  SurveyResults({
    super.key,
    required List<StepResult> results,
    List<SurveyStep> steps = const [],
    required super.child,
  }) : results = List.unmodifiable(results),
       steps = List.unmodifiable(steps);

  static final RegExp _placeholder = RegExp(r'\{([^{}]+)\}');

  /// The results up to now, in the order in which the user gave them.
  final List<StepResult> results;

  /// The steps of the survey. [fill] uses them to show a value as the user saw it.
  final List<SurveyStep> steps;

  /// The results of the survey that contains [context].
  static SurveyResults of(BuildContext context) => maybeOf(context)!;

  /// Same as [of], but null when [context] is not in a survey.
  static SurveyResults? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SurveyResults>();

  /// The newest result of the step with [stepId], or null.
  StepResult? resultOf(String stepId) =>
      results.where((result) => result.stepId == stepId).lastOrNull;

  /// The newest value of the step with [stepId], or null.
  dynamic valueOf(String stepId) => resultOf(stepId)?.value;

  /// Replaces each `{stepId}` in [text] with the value of that step.
  ///
  /// A placeholder with no result stays as it is. An option is shown as its
  /// text, and a date in the format of its step. The options of a multi select
  /// step are joined with a comma.
  String fill(String text) => text.replaceAllMapped(_placeholder, (match) {
    final String stepId = match[1]!;
    final dynamic value = valueOf(stepId);
    return switch (value) {
      null => match[0]!,
      final List<SelectOption> options =>
        options.map((option) => option.text).join(', '),
      _ => _label(stepId, value),
    };
  });

  String _label(String stepId, Object value) {
    final SurveyStep? step = steps
        .where((step) => step.id == stepId)
        .firstOrNull;
    if (step is SingleSelectStep) {
      final SelectOption? option = step.options
          .where((option) => option.value == value)
          .firstOrNull;
      if (option != null) {
        return option.text;
      }
    }
    final String? pattern = step is SurveyRequestStep
        ? datePatternOf(step)
        : null;
    if (pattern != null) {
      final DateTime? date = DateTime.tryParse(value.toString());
      if (date != null) {
        return DateFormat(pattern).format(date);
      }
    }
    return value.toString();
  }

  @override
  bool updateShouldNotify(SurveyResults oldWidget) =>
      !listEquals(results, oldWidget.results) ||
      !listEquals(steps, oldWidget.steps);
}
