import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:survey_composer/src/model/step_json.dart';
import 'package:survey_composer/src/model/survey_document.dart';
import 'package:survey_composer/src/ui/undo_keys.dart';
import 'package:survey_composer/src/ui/editor/json_fields.dart';

/// The JSON of a custom step. Only the app knows its other fields.
class RawStepEditor extends StatefulWidget {
  const RawStepEditor({super.key, required this.document});

  final SurveyDocument document;

  @override
  State<RawStepEditor> createState() => _RawStepEditorState();
}

class _RawStepEditorState extends State<RawStepEditor> {
  /// The JSON of the step when the field last showed it.
  late String _shown = _stepJson;
  late final TextEditingController _controller = TextEditingController(
    text: _shown,
  );
  String? _error;

  String get _stepJson =>
      const JsonEncoder.withIndent('  ').convert(widget.document.selectedStep);

  @override
  void didUpdateWidget(RawStepEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    // text that is not applied stays in the field
    if (_controller.text == _shown && _shown != _stepJson) {
      _shown = _stepJson;
      _controller.text = _shown;
      _error = null;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return EditorSection(
      title: 'JSON of the custom step',
      children: [
        TextUndo(
          child: TextField(
            controller: _controller,
            minLines: 8,
            maxLines: 20,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
            decoration: InputDecoration(
              helperText:
                  'Add your fields here. Your app needs a converter for this stepType in '
                  'stepsConverters.',
              errorText: _error,
            ),
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: FilledButton.tonal(
            onPressed: _apply,
            child: const Text('Apply the JSON'),
          ),
        ),
      ],
    );
  }

  void _apply() {
    try {
      final Json step = checkStep(jsonDecode(_controller.text), 'The step');
      widget.document.replaceSelected(step);
    } on FormatException catch (error) {
      setState(() => _error = error.message);
    }
  }
}
