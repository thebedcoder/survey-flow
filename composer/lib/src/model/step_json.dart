import 'package:survey_flow/survey_flow.dart';

/// One JSON object of a survey: a step, a button, an option, an image or a condition.
typedef Json = Map<String, dynamic>;

/// The groups of steps that have the same fields.
enum StepKind {
  information,
  singleSelect,
  multiSelect,
  text,
  number,
  date,
  custom,
}

/// The step types that the package knows, with the names that the composer shows.
const Map<String, String> stepTypeNames = {
  'information': 'Information',
  'singleSelect': 'Single select',
  'multiSelect': 'Multi select',
  'textRequest': 'Text question',
  'numberRequest': 'Number question',
  'dateRequest': 'Date question',
};

const Map<StepKind, List<String>> answerTypes = {
  StepKind.text: ['text', 'textMultiline', 'name', 'email'],
  StepKind.number: ['numberInt', 'numberDouble'],
  StepKind.date: ['date', 'time', 'dateAndTime'],
};

const Set<String> _commonKeys = {
  'id',
  'stepType',
  'title',
  'description',
  'backgroundImage',
};

const Set<String> _requestKeys = {
  'hint',
  'type',
  'primaryButton',
  'secondaryButton',
  'buttonsAlignment',
};

const Map<StepKind, Set<String>> _keys = {
  StepKind.information: {
    'image',
    'primaryButton',
    'secondaryButton',
    'buttonsAlignment',
  },
  StepKind.singleSelect: {'options'},
  StepKind.multiSelect: {
    'options',
    'primaryButton',
    'minimumAmountOfOptionsSelected',
    'maximumAmountOfOptionsSelected',
  },
  StepKind.text: _requestKeys,
  StepKind.number: _requestKeys,
  StepKind.date: {..._requestKeys, 'dateFormat'},
};

/// The value as a JSON object, or null when it is something else.
Json? asJson(Object? value) => value is Json ? value : null;

/// The JSON objects of a list. Other values are left out.
List<Json> asJsonList(Object? value) =>
    value is List ? value.whereType<Json>().toList() : const [];

StepKind kindOf(Json step) {
  switch (step['stepType']) {
    case 'information':
      return StepKind.information;
    case 'singleSelect':
      return StepKind.singleSelect;
    case 'multiSelect':
      return StepKind.multiSelect;
    case 'textRequest':
      return StepKind.text;
    case 'numberRequest':
      return StepKind.number;
    case 'dateRequest':
      return StepKind.date;
    case 'request':
      for (final entry in answerTypes.entries) {
        if (entry.value.contains(step['type'])) {
          return entry.key;
        }
      }
      return StepKind.text;
  }
  return StepKind.custom;
}

String typeNameOf(Json step) {
  final String type = '${step['stepType']}';
  if (type == 'request') {
    return stepTypeNames['${kindOf(step).name}Request']!;
  }
  return stepTypeNames[type] ?? type;
}

String? idOf(Json step) {
  final Object? id = step['id'];
  return id is String && id.isNotEmpty ? id : null;
}

/// The title of a step for lists. A step without a title shows its id.
String labelOf(Json step) {
  final String title = '${step['title'] ?? ''}'.trim();
  return title.isEmpty ? idOf(step) ?? 'Step without a title' : title;
}

/// The number in [text], or null. JSON has no infinity and no NaN.
num? parseNumber(String text) {
  final num? number = num.tryParse(text.trim());
  return number != null && number.isFinite ? number : null;
}

/// The buttons or options that leave a step, as the package reads them.
List<Json> exitsOf(Json step) {
  final Json? primary = asJson(step['primaryButton']);
  final Json? secondary = asJson(step['secondaryButton']);
  switch (kindOf(step)) {
    case StepKind.singleSelect:
      return asJsonList(step['options']);
    case StepKind.multiSelect:
      return [primary ?? newButton('Next')];
    default:
      return [primary ?? newButton('Next'), ?secondary];
  }
}

/// True when the survey ends at [exit]. Then the package does not use its conditions.
bool endsSurvey(Json exit, {required bool isLast}) =>
    isLast || exit['action'] == StepActions.submit;

/// True when the package compares the answer of the step with conditions.
bool hasAnswer(StepKind kind) => answerTypes.containsKey(kind);

Json newButton(String text, {String action = StepActions.next}) => {
  'text': text,
  'action': action,
  if (action == StepActions.skip) ...{'style': 'text', 'type': 'secondary'},
};

Json newOption(int number) => {
  'text': 'Option $number',
  'value': 'option_$number',
};

/// A new step of [type], with all fields that the package needs.
Json newStep(String type, String id) {
  final Json step = {
    'id': id,
    'stepType': type,
    'title': switch (type) {
      'information' => 'A new information step',
      'customStep' => 'A custom step',
      _ => 'A new question',
    },
  };
  _addRequired(step);
  return step;
}

void _addRequired(Json step) {
  final StepKind kind = kindOf(step);
  if (kind == StepKind.singleSelect || kind == StepKind.multiSelect) {
    step.putIfAbsent('options', () => [newOption(1), newOption(2)]);
  }
  if (hasAnswer(kind)) {
    step.putIfAbsent('type', () => answerTypes[kind]!.first);
  }
  if (kind != StepKind.singleSelect && kind != StepKind.custom) {
    step.putIfAbsent('primaryButton', () => newButton('Next'));
  }
}

/// Changes the type of a step. Fields that the new type does not have or cannot read are removed.
void changeStepType(Json step, String type) {
  step['stepType'] = type;
  final StepKind kind = kindOf(step);
  final Set<String>? keys = _keys[kind];
  if (keys != null) {
    step.removeWhere(
      (key, value) =>
          !_commonKeys.contains(key) &&
          !(keys.contains(key) && _canRead(type, key, value)),
    );
  }
  if (!(answerTypes[kind]?.contains(step['type']) ?? true)) {
    step.remove('type');
  }
  _addRequired(step);
}

/// A custom step can use the same key for a value of a different type.
bool _canRead(String type, String key, Object? value) {
  try {
    const SurveyStepConverter().fromJson({...newStep(type, ''), key: value});
    return true;
  } catch (_) {
    // the package throws a TypeError or an ArgumentError here
    return false;
  }
}
