import 'package:material_ui/material_ui.dart';
import 'package:survey_composer/src/browser/browser.dart';
import 'package:survey_composer/src/model/survey_document.dart';
import 'package:survey_composer/src/ui/undo_keys.dart';

/// Asks for the JSON of a survey. Returns the steps, or null when the user cancels.
class ImportDialog extends StatefulWidget {
  const ImportDialog({super.key});

  @override
  State<ImportDialog> createState() => _ImportDialogState();
}

class _ImportDialogState extends State<ImportDialog> {
  final TextEditingController _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Import JSON'),
      content: SizedBox(
        width: 560,
        child: TextUndo(
          child: TextField(
            controller: _controller,
            autofocus: true,
            minLines: 12,
            maxLines: 12,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
            decoration: InputDecoration(
              labelText: 'JSON of the survey',
              alignLabelWithHint: true,
              helperText:
                  'It replaces the survey in the composer. You can undo this.',
              errorText: _error,
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: _openFile, child: const Text('Open a file')),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _import, child: const Text('Import')),
      ],
    );
  }

  Future<void> _openFile() async {
    final String? text = await pickTextFile();
    if (text != null && mounted) {
      setState(() => _controller.text = text);
    }
  }

  void _import() {
    try {
      Navigator.of(context).pop(parseSurvey(_controller.text));
    } on FormatException catch (error) {
      setState(() => _error = error.message);
    }
  }
}
