import 'package:material_ui/material_ui.dart';
import 'package:survey_composer/src/model/step_json.dart';
import 'package:survey_composer/src/model/survey_document.dart';
import 'package:survey_composer/src/ui/editor/exit_editor.dart';
import 'package:survey_composer/src/ui/editor/json_fields.dart';

/// The options of a single select or a multi select step.
class OptionsEditor extends StatelessWidget {
  const OptionsEditor({super.key, required this.document, required this.step});

  final SurveyDocument document;
  final Json step;

  List<dynamic> get _options => step['options'];

  @override
  Widget build(BuildContext context) {
    final StepKind kind = kindOf(step);
    return EditorSection(
      title: 'Options',
      children: [
        if (kind == StepKind.multiSelect)
          FieldRow(
            children: [
              _limit('minimumAmountOfOptionsSelected', 'Minimum to select'),
              _limit('maximumAmountOfOptionsSelected', 'Maximum to select'),
            ],
          ),
        for (final (int i, Json option) in asJsonList(_options).indexed)
          _option(context, i, option, kind),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: FilledButton.tonalIcon(
            onPressed: _add,
            icon: const Icon(Icons.add),
            label: const Text('Add option'),
          ),
        ),
      ],
    );
  }

  Widget _limit(String name, String label) => JsonTextField(
    document: document,
    json: step,
    name: name,
    label: label,
    isNumber: true,
  );

  Widget _option(BuildContext context, int index, Json option, StepKind kind) {
    return Container(
      key: ObjectKey(option),
      padding: const EdgeInsets.fromLTRB(12, 4, 4, 12),
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _optionHeader(context, index),
          Padding(
            padding: const EdgeInsets.only(right: 8, top: 4),
            child: FieldColumn(
              children: [
                FieldRow(
                  children: [
                    _text(option, 'text', 'Text', required: true),
                    _text(option, 'value', 'Value in the results'),
                  ],
                ),
                _text(option, 'description', 'Description'),
                if (kind == StepKind.singleSelect)
                  ExitEditor(document: document, exit: option, kind: kind),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _optionHeader(BuildContext context, int index) {
    return Row(
      children: [
        Expanded(
          child: Text(
            'Option ${index + 1}',
            style: Theme.of(context).textTheme.labelLarge,
          ),
        ),
        IconButton(
          tooltip: 'Move option ${index + 1} up',
          onPressed: index == 0 ? null : () => _move(index, index - 1),
          icon: const Icon(Icons.arrow_upward),
        ),
        IconButton(
          tooltip: 'Move option ${index + 1} down',
          onPressed: index == _options.length - 1
              ? null
              : () => _move(index, index + 1),
          icon: const Icon(Icons.arrow_downward),
        ),
        IconButton(
          tooltip: 'Delete option ${index + 1}',
          onPressed: () => document.edit(() => _options.removeAt(index)),
          icon: const Icon(Icons.close),
        ),
      ],
    );
  }

  Widget _text(
    Json option,
    String name,
    String label, {
    bool required = false,
  }) => JsonTextField(
    document: document,
    json: option,
    name: name,
    label: label,
    required: required,
  );

  void _move(int from, int to) =>
      document.edit(() => _options.insert(to, _options.removeAt(from)));

  void _add() => document.edit(() {
    final Set<Object?> values = {
      for (final Json option in asJsonList(_options)) option['value'],
    };
    int number = _options.length + 1;
    while (values.contains('option_$number')) {
      number++;
    }
    _options.add(newOption(number));
  });
}
