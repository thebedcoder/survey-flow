import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Ctrl+Z and Cmd+Z for [undo], and the same keys with Shift for [redo].
Map<ShortcutActivator, T> undoKeys<T>({required T undo, required T redo}) => {
  for (final bool mac in [true, false]) ...{
    SingleActivator(LogicalKeyboardKey.keyZ, meta: mac, control: !mac): undo,
    SingleActivator(
      LogicalKeyboardKey.keyZ,
      meta: mac,
      control: !mac,
      shift: true,
    ): redo,
  },
};

/// Makes the undo keys change the text of the fields in [child], not the survey.
class TextUndo extends StatelessWidget {
  const TextUndo({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Shortcuts(
      shortcuts: undoKeys<Intent>(
        undo: const UndoTextIntent(SelectionChangedCause.keyboard),
        redo: const RedoTextIntent(SelectionChangedCause.keyboard),
      ),
      child: child,
    );
  }
}
