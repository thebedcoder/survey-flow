import 'package:survey_composer/src/model/conditions.dart';
import 'package:survey_composer/src/model/step_json.dart';
import 'package:survey_flow/survey_flow.dart';

/// Where a survey goes when no condition of a button is true.
enum FlowFallback {
  /// The step below.
  next,

  /// The end of the survey.
  end,

  /// Not possible, because one condition is always true.
  none,
}

/// One condition of a button.
class FlowRule {
  const FlowRule({required this.text, required this.stepId, this.target});

  final String text;
  final String stepId;

  /// The index of the step, or null when no step has [stepId].
  final int? target;
}

/// One way to leave a step: a button or an option.
class FlowExit {
  const FlowExit({
    required this.label,
    required this.rules,
    required this.fallback,
  });

  final String label;
  final List<FlowRule> rules;
  final FlowFallback fallback;
}

/// Follows the same rules as `SurveyFlow`: the first true condition selects the step, and
/// conditions do nothing on the last step or with a submit action.
List<List<FlowExit>> buildFlow(List<Json> steps) => [
  for (int i = 0; i < steps.length; i++)
    [for (final Json exit in exitsOf(steps[i])) _exit(steps, i, exit)],
];

FlowExit _exit(List<Json> steps, int index, Json exit) {
  final String label = '${exit['text'] ?? ''}';
  if (exit['action'] == StepActions.submit || index == steps.length - 1) {
    return FlowExit(label: label, rules: const [], fallback: FlowFallback.end);
  }
  final List<FlowRule> rules = [];
  FlowFallback fallback = FlowFallback.next;
  for (final Json condition in asJsonList(exit['navigationConditions'])) {
    final String stepId = '${condition['nextStepId'] ?? ''}';
    final int target = steps.indexWhere((step) => idOf(step) == stepId);
    rules.add(
      FlowRule(
        text: describeCondition(condition, kindOf(steps[index])),
        stepId: stepId,
        target: target < 0 ? null : target,
      ),
    );
    if (conditionType(condition) == 'nextStep') {
      fallback = target < 0 ? FlowFallback.next : FlowFallback.none;
      break;
    }
  }
  return FlowExit(label: label, rules: rules, fallback: fallback);
}

/// The indexes of the steps that a user can get to from the first step.
Set<int> reachableSteps(List<List<FlowExit>> flow) {
  final Set<int> reached = {};
  final List<int> open = [if (flow.isNotEmpty) 0];
  while (open.isNotEmpty) {
    final int index = open.removeLast();
    if (!reached.add(index)) {
      continue;
    }
    for (final FlowExit exit in flow[index]) {
      open.addAll([for (final rule in exit.rules) ?rule.target]);
      if (exit.fallback == FlowFallback.next) {
        open.add(index + 1);
      }
    }
  }
  return reached;
}
