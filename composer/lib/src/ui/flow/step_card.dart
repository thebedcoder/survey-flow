import 'package:material_ui/material_ui.dart';
import 'package:survey_composer/src/model/step_json.dart';
import 'package:survey_composer/src/model/survey_document.dart';
import 'package:survey_composer/src/ui/flow/flow_layout.dart';

IconData iconOf(StepKind kind) => switch (kind) {
  StepKind.information => Icons.info_outline,
  StepKind.singleSelect => Icons.radio_button_checked,
  StepKind.multiSelect => Icons.check_box_outlined,
  StepKind.text => Icons.short_text,
  StepKind.number => Icons.numbers,
  StepKind.date => Icons.calendar_today_outlined,
  StepKind.custom => Icons.extension_outlined,
};

/// A step in the flow view, with one line for each button, option and condition.
class StepCard extends StatelessWidget {
  const StepCard({
    super.key,
    required this.document,
    required this.index,
    required this.rows,
    required this.scale,
  });

  final SurveyDocument document;
  final int index;
  final List<FlowRow> rows;
  final double scale;

  bool get _selected => document.selected == index;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Semantics(
      selected: _selected,
      child: Material(
        color: colors.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
            color: _selected ? colors.primary : colors.outlineVariant,
            width: _selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          onTap: () => document.select(index),
          child: Column(
            children: [
              SizedBox(height: headerHeight * scale, child: _header(context)),
              for (final FlowRow row in rows)
                SizedBox(height: rowHeight * scale, child: _row(context, row)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Json step = document.steps[index];
    final bool hasProblem = document.problems.any((p) => p.step == index);
    return Row(
      children: [
        ReorderableDragStartListener(
          index: index,
          child: Tooltip(
            message: 'Drag to move',
            mouseCursor: SystemMouseCursors.grab,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Icon(
                iconOf(kindOf(step)),
                color: theme.colorScheme.primary,
              ),
            ),
          ),
        ),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                labelOf(step),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall,
              ),
              Text(
                '${typeNameOf(step)} · ${idOf(step) ?? 'no ID'}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        if (hasProblem)
          Icon(
            Icons.error_outline,
            size: 20,
            color: theme.colorScheme.error,
            semanticLabel: 'This step has a problem',
          ),
        _menu(context),
      ],
    );
  }

  Widget _menu(BuildContext context) {
    return MenuAnchor(
      menuChildren: [
        MenuItemButton(
          onPressed: index == 0
              ? null
              : () => document.moveStep(index, index - 1),
          child: const Text('Move up'),
        ),
        MenuItemButton(
          onPressed: index == document.steps.length - 1
              ? null
              : () => document.moveStep(index, index + 1),
          child: const Text('Move down'),
        ),
        MenuItemButton(
          onPressed: () => document.copyStep(index),
          child: const Text('Make a copy'),
        ),
        MenuItemButton(
          onPressed: () => document.removeStep(index),
          child: const Text('Delete'),
        ),
      ],
      builder: (context, controller, _) => IconButton(
        tooltip: 'Actions for step ${index + 1}',
        onPressed: () =>
            controller.isOpen ? controller.close() : controller.open(),
        icon: const Icon(Icons.more_vert),
      ),
    );
  }

  Widget _row(BuildContext context, FlowRow row) {
    final ThemeData theme = Theme.of(context);
    final TextStyle? style = theme.textTheme.bodyMedium;
    final Color jump = theme.colorScheme.tertiary;
    return Padding(
      padding: const EdgeInsets.only(left: 48, right: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              row.label ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style,
            ),
          ),
          if (row.condition != null || row.destination != null)
            Expanded(
              child: Text(
                [
                  ?row.condition,
                  if (row.destination case final String destination)
                    '→ $destination'
                  else
                    '→ next step',
                ].join(' '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: style?.copyWith(
                  color: row.target == null
                      ? theme.colorScheme.onSurfaceVariant
                      : jump,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
