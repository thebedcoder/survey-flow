import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:survey_composer/src/model/sample_survey.dart';
import 'package:survey_composer/src/model/step_json.dart';
import 'package:survey_composer/src/model/survey_document.dart';
import 'package:survey_composer/src/ui/editor/step_editor.dart';
import 'package:survey_composer/src/ui/flow/flow_panel.dart';
import 'package:survey_composer/src/ui/import_dialog.dart';
import 'package:survey_composer/src/ui/output_panel.dart';

const double _wideLayout = 1180;

/// The flow, the editor and the preview: side by side, or in tabs on a small screen.
class ComposerPage extends StatelessWidget {
  const ComposerPage({super.key, required this.document});

  final SurveyDocument document;

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: {
        for (final bool mac in [true, false]) ...{
          SingleActivator(LogicalKeyboardKey.keyZ, meta: mac, control: !mac):
              document.undo,
          SingleActivator(
            LogicalKeyboardKey.keyZ,
            meta: mac,
            control: !mac,
            shift: true,
          ): document.redo,
        },
      },
      child: Focus(
        autofocus: true,
        child: ListenableBuilder(
          listenable: document,
          builder: (context, _) {
            final Widget flow = FlowPanel(document: document);
            final Widget editor = StepEditor(document: document);
            final Widget output = OutputPanel(document: document);
            return MediaQuery.sizeOf(context).width >= _wideLayout
                ? _wide(context, flow, editor, output)
                : _tabs(context, flow, editor, output);
          },
        ),
      ),
    );
  }

  Widget _wide(
    BuildContext context,
    Widget flow,
    Widget editor,
    Widget output,
  ) {
    return Scaffold(
      appBar: _appBar(context, showTitle: true),
      body: Row(
        children: [
          Expanded(flex: 5, child: flow),
          const VerticalDivider(width: 1),
          Expanded(flex: 5, child: editor),
          const VerticalDivider(width: 1),
          Expanded(flex: 4, child: output),
        ],
      ),
    );
  }

  Widget _tabs(
    BuildContext context,
    Widget flow,
    Widget editor,
    Widget output,
  ) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: _appBar(
          context,
          showTitle: MediaQuery.sizeOf(context).width >= 700,
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Flow'),
              Tab(text: 'Edit step'),
              Tab(text: 'Preview'),
            ],
          ),
        ),
        body: TabBarView(children: [flow, editor, output]),
      ),
    );
  }

  AppBar _appBar(
    BuildContext context, {
    required bool showTitle,
    PreferredSizeWidget? bottom,
  }) {
    return AppBar(
      title: showTitle ? const Text('Survey composer') : null,
      titleTextStyle: Theme.of(context).textTheme.titleMedium,
      bottom: bottom,
      shape: Border(
        bottom: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      actionsPadding: const EdgeInsets.symmetric(horizontal: 8),
      actions: [
        IconButton(
          tooltip: 'Undo',
          onPressed: document.canUndo ? document.undo : null,
          icon: const Icon(Icons.undo),
        ),
        IconButton(
          tooltip: 'Redo',
          onPressed: document.canRedo ? document.redo : null,
          icon: const Icon(Icons.redo),
        ),
        const SizedBox(width: 8),
        if (showTitle) ...[
          for (final command in _commands(context).entries)
            TextButton(onPressed: command.value, child: Text(command.key)),
        ] else
          MenuAnchor(
            menuChildren: [
              for (final command in _commands(context).entries)
                MenuItemButton(
                  onPressed: command.value,
                  child: Text(command.key),
                ),
            ],
            builder: (context, controller, _) => IconButton(
              tooltip: 'Survey',
              onPressed: () =>
                  controller.isOpen ? controller.close() : controller.open(),
              icon: const Icon(Icons.more_vert),
            ),
          ),
      ],
    );
  }

  Map<String, VoidCallback> _commands(BuildContext context) => {
    'New': () => document.replaceAll(const []),
    'Sample': () => document.replaceAll(sampleSurvey),
    'Import JSON': () => _import(context),
  };

  Future<void> _import(BuildContext context) async {
    final List<Json>? steps = await showDialog<List<Json>>(
      context: context,
      builder: (_) => const ImportDialog(),
    );
    if (steps != null) {
      document.replaceAll(steps);
    }
  }
}
