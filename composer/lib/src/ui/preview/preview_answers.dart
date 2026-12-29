import 'package:material_ui/material_ui.dart';
import 'package:survey_flow/survey_flow.dart';

/// The end of the preview: the answers that the app gets in `onSubmit`.
class PreviewAnswers extends StatelessWidget {
  const PreviewAnswers({super.key, required this.answers});

  final List<StepResult> answers;

  @override
  Widget build(BuildContext context) {
    final TextTheme texts = Theme.of(context).textTheme;
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 24),
          Text('End of the survey', style: texts.headlineSmall),
          const SizedBox(height: 8),
          Text(
            answers.isEmpty
                ? 'Your app gets no answers.'
                : 'Your app gets these answers in onSubmit:',
          ),
          const SizedBox(height: 16),
          for (final StepResult answer in answers)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(answer.stepId),
              subtitle: Text(_text(answer.value)),
            ),
        ],
      ),
    );
  }

  String _text(Object? value) => value is List<SelectOption>
      ? value.map((option) => option.value).join(', ')
      : '$value';
}
