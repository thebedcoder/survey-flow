import 'package:survey_composer/src/model/conditions.dart';
import 'package:survey_composer/src/model/flow.dart';
import 'package:survey_composer/src/model/step_json.dart';
import 'package:survey_flow/survey_flow.dart';

/// Something in the survey that will not work as expected in the app.
class Problem {
  const Problem(this.step, this.message);

  /// The index of the step.
  final int step;
  final String message;
}

final RegExp _placeholder = RegExp(r'\{([^{}]+)\}');

/// [flow] is the result of [buildFlow] for [steps].
List<Problem> findProblems(List<Json> steps, List<List<FlowExit>> flow) {
  final Set<int> reachable = reachableSteps(flow);
  final Set<String> ids = {for (final step in steps) ?idOf(step)};
  final Set<String> seen = {};
  return [
    for (int i = 0; i < steps.length; i++)
      for (final String message in [
        ..._idProblems(steps[i], seen),
        ..._textProblems(steps[i], ids),
        ..._optionProblems(steps[i]),
        ..._imageProblems(steps[i]),
        for (final Json exit in exitsOf(steps[i]))
          ..._exitProblems(
            exit,
            kind: kindOf(steps[i]),
            ids: ids,
            isLast: i == steps.length - 1,
          ),
        if (!reachable.contains(i)) 'No path leads to this step.',
      ])
        Problem(i, message),
  ];
}

List<String> _idProblems(Json step, Set<String> seen) {
  final String? id = idOf(step);
  return [
    if (id == null)
      'The step has no ID. Its answer gets the ID "not defined".'
    else if (!seen.add(id))
      'An earlier step also has the ID "$id".',
  ];
}

List<String> _textProblems(Json step, Set<String> ids) => [
  if ('${step['title'] ?? ''}'.trim().isEmpty) 'The step has no title.',
  for (final String key in ['title', 'description'])
    for (final match in _placeholder.allMatches('${step[key] ?? ''}'))
      if (!ids.contains(match[1]))
        'The $key uses {${match[1]}}, but no step has this ID.',
];

List<String> _optionProblems(Json step) {
  final StepKind kind = kindOf(step);
  if (kind != StepKind.singleSelect && kind != StepKind.multiSelect) {
    return const [];
  }
  final List<Json> options = asJsonList(step['options']);
  final num min = _number(step['minimumAmountOfOptionsSelected']) ?? 0;
  final num? max = _number(step['maximumAmountOfOptionsSelected']);
  final Set<String> values = {};
  return [
    if (options.isEmpty) 'The step has no options.',
    for (final Json option in options)
      if (option['value'] == null || option['value'] == '')
        'The option "${option['text']}" has no value.'
      else if (!values.add('${option['value']}'))
        'Two options have the value "${option['value']}".',
    if (kind == StepKind.multiSelect && min > options.length)
      'The minimum is more than the number of options.',
    if (kind == StepKind.multiSelect && max != null && max < min)
      'The maximum is less than the minimum.',
    if (kind == StepKind.multiSelect && max != null && max < 1)
      'The maximum must be 1 or more.',
  ];
}

num? _number(Object? value) => value is num ? value : null;

List<String> _imageProblems(Json step) => [
  for (final String key in ['image', 'backgroundImage'])
    if (asJson(step[key]) case final Json image)
      if ('${image['path'] ?? ''}'.trim().isEmpty)
        key == 'image'
            ? 'The image has no path.'
            : 'The background image has no path.',
];

List<String> _exitProblems(
  Json exit, {
  required StepKind kind,
  required Set<String> ids,
  required bool isLast,
}) {
  final String text = '${exit['text'] ?? ''}'.trim();
  final String name = kind == StepKind.singleSelect ? 'option' : 'button';
  final List<Json> conditions = asJsonList(exit['navigationConditions']);
  final Json? predicate = asJson(exit['predicate']);
  final bool ends = endsSurvey(exit, isLast: isLast);
  return [
    if (text.isEmpty) 'The step has a $name without text.',
    if ('${exit['action'] ?? StepActions.next}'.trim().isEmpty)
      'The $name "$text" has no action.',
    if (conditions.isNotEmpty && ends)
      'The survey ends at "$text", so its conditions do nothing.',
    if (!ends)
      for (final Json condition in conditions) ...[
        if (!ids.contains(condition['nextStepId']))
          'A condition of "$text" goes to a step that does not exist: '
              '"${condition['nextStepId'] ?? ''}".',
        if (kind != StepKind.custom &&
            !usefulConditions(kind).contains(conditionType(condition)))
          'The condition "${conditionNames[conditionType(condition)]}" of '
              '"$text" is not useful for this type of step.',
        if (conditionValueProblem(condition, kind) case final String problem)
          'A condition of "$text" $problem.',
      ],
    if (predicate != null)
      if (conditionValueProblem(predicate, kind) case final String problem)
        'The rule that enables "$text" $problem.',
    if (predicate != null && !hasAnswer(kind) && kind != StepKind.custom)
      'The rule that enables "$text" gets no answer on this type of step.',
  ];
}
