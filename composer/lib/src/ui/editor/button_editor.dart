import 'package:material_ui/material_ui.dart';
import 'package:survey_composer/src/model/step_json.dart';
import 'package:survey_composer/src/model/survey_document.dart';
import 'package:survey_composer/src/ui/editor/exit_editor.dart';
import 'package:survey_composer/src/ui/editor/json_fields.dart';

/// The fields of a `StepButton`.
class ButtonEditor extends StatelessWidget {
  const ButtonEditor({
    super.key,
    required this.document,
    required this.button,
    required this.kind,
  });

  final SurveyDocument document;
  final Json button;
  final StepKind kind;

  /// The package gives the answer to the rule only on these steps.
  bool get _hasAnswer =>
      kind == StepKind.text || kind == StepKind.number || kind == StepKind.date;

  @override
  Widget build(BuildContext context) {
    final Json? predicate = asJson(button['predicate']);
    return FieldColumn(
      children: [
        JsonTextField(
          document: document,
          json: button,
          name: 'text',
          label: 'Text',
          required: true,
        ),
        FieldRow(
          children: [
            JsonDropdown(
              document: document,
              json: button,
              name: 'style',
              label: 'Style',
              defaultValue: 'elevated',
              values: const {
                'elevated': 'Filled',
                'outlined': 'Outlined',
                'text': 'Text only',
              },
            ),
            JsonDropdown(
              document: document,
              json: button,
              name: 'type',
              label: 'Colors',
              defaultValue: 'primary',
              values: const {'primary': 'Primary', 'secondary': 'Secondary'},
            ),
          ],
        ),
        ExitEditor(document: document, exit: button, kind: kind),
        if (_hasAnswer || predicate != null)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: const Text('Disable the button until the answer is correct'),
            value: predicate != null,
            onChanged: (on) => document.edit(() {
              if (on!) {
                button['predicate'] = <String, dynamic>{'type': 'notEmpty'};
              } else {
                button.remove('predicate');
              }
            }),
          ),
        if (predicate != null)
          ConditionFields(
            document: document,
            condition: predicate,
            kind: kind,
            label: 'The answer is correct if it',
          ),
      ],
    );
  }
}
