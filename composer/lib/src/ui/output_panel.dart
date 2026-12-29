import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:survey_composer/src/browser/browser.dart';
import 'package:survey_composer/src/model/survey_document.dart';
import 'package:survey_composer/src/ui/preview/survey_preview.dart';

const String _dartCode = '''
final List<SurveyStep> steps =
    (jsonDecode(json) as List)
        .cast<Map<String, dynamic>>()
        .map(const SurveyStepConverter().fromJson)
        .toList();

SurveyFlow(initialSteps: steps, onFinish: () {});''';

/// The result: the survey as the app shows it, or its JSON.
class OutputPanel extends StatefulWidget {
  const OutputPanel({super.key, required this.document});

  final SurveyDocument document;

  @override
  State<OutputPanel> createState() => _OutputPanelState();
}

class _OutputPanelState extends State<OutputPanel> {
  bool _showJson = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: false, label: Text('Preview')),
                  ButtonSegment(value: true, label: Text('JSON')),
                ],
                selected: {_showJson},
                onSelectionChanged: (value) =>
                    setState(() => _showJson = value.single),
              ),
              FilledButton.icon(
                onPressed: () => downloadText('survey.json', _json),
                icon: const Icon(Icons.download),
                label: const Text('Download JSON'),
              ),
            ],
          ),
        ),
        Expanded(
          child: _showJson
              ? _jsonView(context)
              : SurveyPreview(document: widget.document),
        ),
      ],
    );
  }

  String get _json => widget.document.json;

  Widget _jsonView(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        _code(context, 'Survey', _json),
        const SizedBox(height: 16),
        _code(context, 'Use it in your app', _dartCode),
      ],
    );
  }

  Widget _code(BuildContext context, String title, String code) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(title, style: Theme.of(context).textTheme.titleSmall),
            ),
            TextButton.icon(
              onPressed: () => _copy(context, code),
              icon: const Icon(Icons.copy, size: 18),
              label: const Text('Copy'),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: colors.surfaceContainer,
            borderRadius: BorderRadius.circular(8),
          ),
          child: SelectableText(
            code,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 12.5,
              height: 1.45,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _copy(BuildContext context, String code) async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: code));
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Copied'),
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        width: 200,
      ),
    );
  }
}
