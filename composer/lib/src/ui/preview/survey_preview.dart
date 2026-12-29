import 'package:material_ui/material_ui.dart';
import 'package:flutter/scheduler.dart';
import 'package:survey_composer/src/model/conditions.dart';
import 'package:survey_composer/src/model/step_json.dart';
import 'package:survey_composer/src/model/survey_document.dart';
import 'package:survey_composer/src/ui/undo_keys.dart';
import 'package:survey_composer/src/ui/colors.dart';
import 'package:survey_composer/src/ui/preview/preview_answers.dart';
import 'package:survey_composer/src/ui/preview/start_page_bucket.dart';
import 'package:survey_flow/survey_flow.dart';

const Size _phone = Size(375, 720);
const Set<String> _packageActions = {
  StepActions.next,
  StepActions.skip,
  StepActions.submit,
};

/// Shows the survey with the widgets of the package, from the selected step.
class SurveyPreview extends StatefulWidget {
  const SurveyPreview({super.key, required this.document});

  final SurveyDocument document;

  @override
  State<SurveyPreview> createState() => _SurveyPreviewState();
}

class _SurveyPreviewState extends State<SurveyPreview> {
  bool _dark = false;

  /// Changes when the survey must start again.
  int _run = 0;
  late int _startPage;
  late int _shownPage;
  String? _json;
  late List<SurveyStep> _steps;
  List<StepResult>? _answers;

  SurveyDocument get _document => widget.document;

  @override
  void initState() {
    super.initState();
    _start(_document.selected);
    _document.addListener(_onDocumentChanged);
  }

  @override
  void dispose() {
    _document.removeListener(_onDocumentChanged);
    super.dispose();
  }

  void _onDocumentChanged() {
    if (_answers != null ||
        _json != _document.json ||
        _shownPage != _document.selected) {
      setState(() => _start(_document.selected));
    }
  }

  void _start(int page) {
    _run++;
    _startPage = page;
    _shownPage = page;
    _answers = null;
    if (_json != _document.json) {
      _json = _document.json;
      _steps = [
        for (final Json step in _document.steps)
          const SurveyStepConverter().fromJson(withoutBrokenRules(step)),
      ];
    }
  }

  void _restart() {
    setState(() => _start(0));
    _document.select(0);
  }

  @override
  Widget build(BuildContext context) {
    if (_steps.isEmpty) {
      return const Center(child: Text('Add a step to see the preview.'));
    }
    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: FittedBox(child: _frame(context)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Wrap(
            alignment: WrapAlignment.center,
            children: [
              TextButton.icon(
                onPressed: _restart,
                icon: const Icon(Icons.replay),
                label: const Text('Start again'),
              ),
              TextButton.icon(
                onPressed: () => setState(() => _dark = !_dark),
                icon: Icon(_dark ? Icons.light_mode : Icons.dark_mode),
                label: Text(_dark ? 'Light theme' : 'Dark theme'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _frame(BuildContext context) {
    return Container(
      width: _phone.width + 16,
      height: _phone.height + 16,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFF1B2126),
        borderRadius: BorderRadius.circular(36),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(size: _phone, padding: EdgeInsets.zero),
          child: Theme(
            data: ThemeData(
              colorSchemeSeed: seedColor,
              brightness: _dark ? Brightness.dark : Brightness.light,
            ),
            child: _answers == null
                ? TextUndo(child: _survey())
                : PreviewAnswers(answers: _answers!),
          ),
        ),
      ),
    );
  }

  Widget _survey() {
    return NotificationListener<ScrollEndNotification>(
      onNotification: _onScrollEnd,
      child: PageStorage(
        key: ValueKey(_run),
        bucket: StartPageBucket(_startPage),
        child: SurveyFlow(
          initialSteps: _steps,
          actionHandler: {
            for (final Json step in _document.steps)
              for (final Json exit in exitsOf(step))
                if (exit['action'] case final String action
                    when !_packageActions.contains(action))
                  action: ([_]) async => StepActions.next,
          },
          widgetHandler: _customStep,
          onSubmit: (results) async {
            setState(() => _answers = List.of(results));
            return const [];
          },
          onFinish: () {},
        ),
      ),
    );
  }

  Widget? _customStep(
    BuildContext context,
    SurveyStep step,
    ButtonPressedCallback onPressed,
  ) {
    if (step is! UnknownStep) {
      return null;
    }
    final Json json = _document.steps[_steps.indexOf(step)];
    return InformationStepWidget(
      step: InformationStep.fromJson({
        ..._buttonsOf(json),
        'title': step.title,
        'description':
            'This is a "${json['stepType']}" step. Your app shows its own widget here.',
        'backgroundImage': json['backgroundImage'],
      }),
      onPressed: onPressed,
    );
  }

  /// The buttons of a custom step, if the package can read them.
  Json _buttonsOf(Json step) {
    final Json rules = withoutBrokenRules(step);
    final Json buttons = {
      for (final String name in ['primaryButton', 'secondaryButton'])
        name: rules[name],
    };
    try {
      InformationStep.fromJson({...buttons, 'title': ''});
      return buttons;
    } catch (_) {
      // a custom step can use these names for other values
      return {};
    }
  }

  /// Selects the step that the user went to in the preview.
  bool _onScrollEnd(ScrollEndNotification notification) {
    final ScrollMetrics metrics = notification.metrics;
    if (metrics is! PageMetrics) {
      return false;
    }
    final ScrollPosition position = Scrollable.of(notification.context!)
        .position;
    final int run = _run;
    // a jump over some steps starts with one page that is not shown
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted || run != _run || position.isScrollingNotifier.value) {
        return;
      }
      _shownPage = (position as PageMetrics).page!.round();
      _document.select(_shownPage);
    });
    return false;
  }
}
