import 'package:material_ui/material_ui.dart';

/// The background of primary buttons and selected options when the survey theme
/// has no color for them.
///
/// In a dark theme, `primaryColor` is the surface color, so the control would
/// not be visible, and `primary` is too light for the white text.
Color defaultAccentColor(BuildContext context) {
  final ThemeData theme = Theme.of(context);
  return theme.colorScheme.brightness == Brightness.dark
      ? theme.colorScheme.inversePrimary
      : theme.primaryColor;
}
