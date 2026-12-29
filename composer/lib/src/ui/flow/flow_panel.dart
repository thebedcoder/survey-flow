import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:survey_composer/src/model/flow.dart';
import 'package:survey_composer/src/model/problems.dart';
import 'package:survey_composer/src/model/step_json.dart';
import 'package:survey_composer/src/model/survey_document.dart';
import 'package:survey_composer/src/ui/flow/flow_layout.dart';
import 'package:survey_composer/src/ui/flow/flow_painter.dart';
import 'package:survey_composer/src/ui/flow/step_card.dart';

const double _padding = 16;

/// The survey as a map: the steps in their order, and the lines of the conditions.
class FlowPanel extends StatefulWidget {
  const FlowPanel({super.key, required this.document});

  final SurveyDocument document;

  @override
  State<FlowPanel> createState() => _FlowPanelState();
}

class _FlowPanelState extends State<FlowPanel> {
  bool _dragging = false;

  SurveyDocument get _document => widget.document;

  @override
  Widget build(BuildContext context) {
    final List<Json> steps = _document.steps;
    return ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(_padding, 12, _padding, 12),
            child: Row(
              children: [
                Expanded(child: _summary(context)),
                _AddStepButton(onSelected: _document.addStep),
              ],
            ),
          ),
          Expanded(
            child: steps.isEmpty
                ? const Center(child: Text('The survey has no steps.'))
                : _map(context, steps),
          ),
        ],
      ),
    );
  }

  Widget _summary(BuildContext context) {
    final int steps = _document.steps.length;
    final List<Problem> problems = _document.problems;
    return Wrap(
      spacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          steps == 1 ? '1 step' : '$steps steps',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        if (problems.isNotEmpty)
          TextButton.icon(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => _document.select(_nextProblem(problems)),
            icon: const Icon(Icons.error_outline, size: 18),
            label: Text(
              problems.length == 1
                  ? '1 problem'
                  : '${problems.length} problems',
            ),
          ),
      ],
    );
  }

  int _nextProblem(List<Problem> problems) => problems
      .map((problem) => problem.step)
      .firstWhere(
        (step) => step > _document.selected,
        orElse: () => problems.first.step,
      );

  Widget _map(BuildContext context, List<Json> steps) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final FlowLayout layout = FlowLayout(
          steps,
          _document.flow,
          max(1, MediaQuery.textScalerOf(context).scale(1)),
          constraints.maxWidth,
        );
        final double cardWidth =
            constraints.maxWidth - _padding * 2 - layout.gutter;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(_padding, 0, _padding, 32),
          child: CustomPaint(
            foregroundPainter: _dragging
                ? null
                : FlowPainter(
                    layout: layout,
                    cardRight: cardWidth,
                    selected: _document.selected,
                    color: colors.tertiary,
                    mutedColor: colors.tertiary.withValues(alpha: 0.45),
                  ),
            child: Padding(
              padding: EdgeInsets.only(right: layout.gutter),
              child: _cards(steps, layout),
            ),
          ),
        );
      },
    );
  }

  bool _goesDown(int index) =>
      index == _document.steps.length - 1 ||
      _document.flow[index].any((exit) => exit.fallback == FlowFallback.next);

  Widget _cards(List<Json> steps, FlowLayout layout) {
    return ReorderableListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      buildDefaultDragHandles: false,
      itemCount: steps.length,
      onReorderStart: (_) => setState(() => _dragging = true),
      onReorderEnd: (_) => setState(() => _dragging = false),
      onReorderItem: _document.moveStep,
      footer: const _EndOfSurvey(),
      itemBuilder: (context, index) => Column(
        key: ObjectKey(steps[index]),
        children: [
          SizedBox(
            height: layout.cardHeight(layout.rows[index].length),
            child: StepCard(
              document: _document,
              index: index,
              rows: layout.rows[index],
              scale: layout.scale,
            ),
          ),
          SizedBox(
            height: cardGap,
            child: _goesDown(index)
                ? Icon(
                    Icons.arrow_downward,
                    size: 16,
                    color: Theme.of(context).colorScheme.outline,
                  )
                : null,
          ),
        ],
      ),
    );
  }
}

class _EndOfSurvey extends StatelessWidget {
  const _EndOfSurvey();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Center(
      child: Text(
        'End of the survey',
        style: theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _AddStepButton extends StatelessWidget {
  const _AddStepButton({required this.onSelected});

  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return MenuAnchor(
      menuChildren: [
        for (final type in stepTypeNames.entries)
          MenuItemButton(
            leadingIcon: Icon(iconOf(kindOf({'stepType': type.key}))),
            onPressed: () => onSelected(type.key),
            child: Text(type.value),
          ),
        MenuItemButton(
          leadingIcon: Icon(iconOf(StepKind.custom)),
          onPressed: () => onSelected('customStep'),
          child: const Text('Custom step'),
        ),
      ],
      builder: (context, controller, _) => FilledButton.icon(
        onPressed: () =>
            controller.isOpen ? controller.close() : controller.open(),
        icon: const Icon(Icons.add),
        label: const Text('Add step'),
      ),
    );
  }
}
