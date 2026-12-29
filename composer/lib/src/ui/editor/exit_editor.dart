import 'package:material_ui/material_ui.dart';
import 'package:survey_composer/src/model/conditions.dart';
import 'package:survey_composer/src/model/step_json.dart';
import 'package:survey_composer/src/model/survey_document.dart';
import 'package:survey_composer/src/ui/editor/json_fields.dart';
import 'package:survey_flow/survey_flow.dart';

const String _custom = 'custom';
const String _nextInList = '';
const Map<String, String> _actions = {
  StepActions.next: 'Save the answer and continue',
  StepActions.skip: 'Skip, do not save the answer',
  StepActions.submit: 'End the survey',
  _custom: 'Custom action of your app',
};

/// The action of a button or an option, and the step that comes after it.
class ExitEditor extends StatelessWidget {
  const ExitEditor({
    super.key,
    required this.document,
    required this.exit,
    required this.kind,
  });

  final SurveyDocument document;
  final Json exit;
  final StepKind kind;

  List<Json> get _conditions => asJsonList(exit['navigationConditions']);

  bool get _ends =>
      exit['action'] == StepActions.submit ||
      document.selected == document.steps.length - 1;

  /// Without an answer to compare, one menu is sufficient.
  bool get _isSimple =>
      usefulConditions(kind).length == 1 &&
      (_conditions.isEmpty ||
          _conditions.length == 1 &&
              conditionType(_conditions.single) == 'nextStep');

  @override
  Widget build(BuildContext context) {
    final String action = '${exit['action'] ?? StepActions.next}';
    final bool isCustom = !_actions.containsKey(action);
    return FieldColumn(
      children: [
        FieldRow(
          children: [
            Dropdown(
              label: 'Action',
              value: isCustom ? _custom : action,
              values: _actions,
              onChanged: (value) => document.edit(
                () =>
                    exit['action'] = value == _custom ? 'action:custom' : value,
              ),
            ),
            if (!_ends && _isSimple) _target(),
          ],
        ),
        if (isCustom)
          JsonTextField(
            document: document,
            json: exit,
            name: 'action',
            label: 'Key of the custom action',
            required: true,
            helper:
                'Add this key to the actionHandler of SurveyFlow. The preview continues '
                'to the next step.',
          ),
        if (!_isSimple && (!_ends || _conditions.isNotEmpty))
          ..._rules(context),
      ],
    );
  }

  Widget _target() => Dropdown(
    label: 'Then go to',
    value: _conditions.firstOrNull?['nextStepId'] ?? _nextInList,
    values: {_nextInList: 'The next step in the list', ..._stepNames},
    onChanged: (id) => document.edit(() {
      if (id == _nextInList) {
        exit.remove('navigationConditions');
      } else {
        exit['navigationConditions'] = <dynamic>[
          <String, dynamic>{'nextStepId': id},
        ];
      }
    }),
  );

  Map<String, String> get _stepNames => {
    for (final Json step in document.steps)
      if (idOf(step) case final String id
          when !identical(step, document.selectedStep))
        id: '${labelOf(step)} ($id)',
  };

  List<Widget> _rules(BuildContext context) => [
    Text(
      _conditions.isEmpty
          ? 'The next step in the list comes after this button.'
          : 'The first condition that is true selects the step. If none is true, the next '
                'step in the list comes.',
    ),
    for (final Json condition in _conditions) _rule(context, condition),
    Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton.icon(
        onPressed: _stepNames.isEmpty ? null : _addRule,
        icon: const Icon(Icons.add),
        label: const Text('Add condition'),
      ),
    ),
  ];

  Widget _rule(BuildContext context, Json condition) {
    return Row(
      key: ObjectKey(condition),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: FieldRow(
            children: [
              ConditionFields(
                document: document,
                condition: condition,
                kind: kind,
                label: 'If the answer',
                canBeAlways: true,
              ),
              JsonDropdown(
                document: document,
                json: condition,
                name: 'nextStepId',
                label: 'Go to',
                values: _stepNames,
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Delete the condition',
          onPressed: () => _deleteRule(condition),
          icon: const Icon(Icons.close),
        ),
      ],
    );
  }

  void _addRule() => document.edit(() {
    final List<dynamic> conditions = exit.putIfAbsent(
      'navigationConditions',
      () => <dynamic>[],
    );
    conditions.add(<String, dynamic>{
      'type': 'notEmpty',
      'nextStepId': _stepNames.keys.last,
    });
  });

  void _deleteRule(Json condition) => document.edit(() {
    final List<dynamic> conditions = exit['navigationConditions'];
    conditions.remove(condition);
    if (conditions.isEmpty) {
      exit.remove('navigationConditions');
    }
  });
}

/// The type and the value of a condition or a predicate.
class ConditionFields extends StatelessWidget {
  const ConditionFields({
    super.key,
    required this.document,
    required this.condition,
    required this.kind,
    required this.label,
    this.canBeAlways = false,
  });

  final SurveyDocument document;
  final Json condition;
  final StepKind kind;
  final String label;
  final bool canBeAlways;

  @override
  Widget build(BuildContext context) {
    final String type = conditionType(condition);
    return FieldColumn(
      children: [
        Dropdown(
          label: label,
          value: type,
          values: {
            for (final name in conditionNames.entries)
              if (usefulConditions(kind).contains(name.key) &&
                  (canBeAlways || name.key != 'nextStep'))
                name.key: name.value,
          },
          onChanged: _setType,
        ),
        if (needsValue(type))
          JsonTextField(
            document: document,
            json: condition,
            name: 'value',
            label: type == 'matches' ? 'Regular expression' : 'Value',
            isNumber: needsNumber(type, kind),
            helper: type == 'matches' && kind == StepKind.date
                ? 'The answer is a text such as 2026-05-30T00:00:00.000.'
                : null,
          ),
      ],
    );
  }

  void _setType(String type) => document.edit(() {
    condition['type'] = type;
    final Object? value = condition['value'];
    if (!needsValue(type)) {
      condition.remove('value');
    } else if (value != null) {
      final Object? converted = needsNumber(type, kind)
          ? num.tryParse('$value')
          : '$value';
      if (converted == null) {
        condition.remove('value');
      } else {
        condition['value'] = converted;
      }
    }
  });
}
