import 'dart:convert';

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

/// Sets the type of a condition, and changes its value to a number or a text if that is necessary.
void changeConditionType(Json condition, String type, StepKind kind) {
  condition['type'] = type;
  final Object? value = condition['value'];
  final Object? converted = switch (value) {
    _ when value == null || !needsValue(type) => null,
    _ when needsNumber(type, kind) => parseNumber('$value'),
    _ => '$value',
  };
  if (converted == null) {
    condition.remove('value');
  } else {
    condition['value'] = converted;
  }
}

/// Text for a condition in the flow view, for example `if > 55`. Null when it is always true.
String? describeCondition(Json condition, StepKind kind) {
  final Object value = condition['value'] ?? '?';
  return switch (conditionType(condition)) {
    'nextStep' => null,
    'notEmpty' when kind == StepKind.number => 'if answered, not 0',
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

/// A copy of [step] without the rules that make the package throw, for example a pattern that
/// the user has not finished.
Json withoutBrokenRules(Json step) {
  final Json copy = jsonDecode(jsonEncode(step));
  final StepKind kind = kindOf(copy);
  bool isBroken(Object? rule) =>
      rule is Json &&
      // the package can compare all values with "equals"
      conditionType(rule) != 'equals' &&
      conditionValueProblem(rule, kind) != null;
  for (final Json exit in exitsOf(copy)) {
    if (isBroken(exit['predicate'])) {
      exit.remove('predicate');
    }
    if (exit['navigationConditions'] case final List<dynamic> conditions) {
      conditions.removeWhere(isBroken);
    }
  }
  return copy;
}
