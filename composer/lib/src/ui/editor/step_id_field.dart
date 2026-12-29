import 'package:material_ui/material_ui.dart';
import 'package:survey_composer/src/model/step_json.dart';
import 'package:survey_composer/src/model/survey_document.dart';
import 'package:survey_composer/src/ui/undo_keys.dart';

/// The id of the selected step. It changes when the user leaves the field, because the
/// conditions that use the id change with it.
class StepIdField extends StatefulWidget {
  const StepIdField({super.key, required this.document});

  final SurveyDocument document;

  @override
  State<StepIdField> createState() => _StepIdFieldState();
}

class _StepIdFieldState extends State<StepIdField> {
  late final Json _step = widget.document.selectedStep!;
  late final TextEditingController _controller = TextEditingController(
    text: idOf(_step),
  );
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      onFocusChange: (focused) {
        if (!focused) {
          _save();
        }
      },
      child: TextUndo(
        child: TextField(
          controller: _controller,
          decoration: InputDecoration(
            labelText: 'ID',
            helperText: 'The name of the answer in the results',
            errorText: _error,
          ),
          onSubmitted: (_) => _save(),
        ),
      ),
    );
  }

  void _save() {
    // the field can lose the focus because a different step is selected
    if (!mounted || !identical(widget.document.selectedStep, _step)) {
      return;
    }
    final bool saved = widget.document.renameSelected(_controller.text.trim());
    setState(() => _error = saved ? null : 'A different step has this ID');
  }
}
