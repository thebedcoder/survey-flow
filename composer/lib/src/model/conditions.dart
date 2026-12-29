import 'package:survey_composer/src/model/step_json.dart';

/// The types of `navigationConditions` and `predicate`, with the names that the composer shows.
const Map<String, String> conditionNames = {
  'nextStep': 'Always',
  'notEmpty': 'Has an answer',
  'equals': 'Is equal to',
  'moreThan': 'Is more than',
  'lessThan': 'Is less than',
  'lengthMoreThan': 'Is longer than',
  'matches': 'Matches the pattern',
};

/// The condition types that can change the result for a kind of step.
///
/// The package compares the answer: a text, a number, or a date as an ISO 8601 text.
Set<String> usefulConditions(StepKind kind) => switch (kind) {
  StepKind.text => conditionNames.keys.toSet(),
  StepKind.number => {
    'nextStep',
    'notEmpty',
    'equals',
    'moreThan',
    'lessThan',
    'matches',
  },
  StepKind.date => {'nextStep', 'notEmpty', 'matches'},
  _ => {'nextStep'},
};

String conditionType(Json condition) => '${condition['type'] ?? 'nextStep'}';

bool needsValue(String type) => type != 'nextStep' && type != 'notEmpty';

bool needsNumber(String type, StepKind kind) =>
    type == 'moreThan' ||
    type == 'lessThan' ||
    type == 'lengthMoreThan' ||
    (type == 'equals' && kind == StepKind.number);

/// Text for a condition in the flow view, for example `if > 55`.
String describeCondition(Json condition) {
  final Object value = condition['value'] ?? '?';
  return switch (conditionType(condition)) {
    'nextStep' => 'always',
    'notEmpty' => 'if answered',
    'equals' => 'if = $value',
    'moreThan' => 'if > $value',
    'lessThan' => 'if < $value',
    'lengthMoreThan' => 'if longer than $value',
    'matches' => 'if matches $value',
    final other => other,
  };
}

/// What is wrong with the value of a condition, or null.
String? conditionValueProblem(Json condition, StepKind kind) {
  final String type = conditionType(condition);
  final Object? value = condition['value'];
  if (!needsValue(type)) {
    return null;
  }
  if (value == null || value == '') {
    return 'has no value';
  }
  if (needsNumber(type, kind)) {
    return value is num ? null : 'needs a number';
  }
  if (type == 'matches') {
    if (value is! String) {
      return 'needs a pattern';
    }
    try {
      RegExp(value);
    } on FormatException {
      return 'has a pattern with an error';
    }
  }
  return null;
}
