part of 'survey_flow_theme.dart';

/// The colors of a survey.
class SFColors {
  const SFColors({
    this.background,
    this.button,
    this.option,
    this.optionSelected,
    this.progressIndicatorColor,
  });

  /// The background of the full-screen survey.
  final Color? background;

  /// The background of primary buttons. The default is the primary color of the app, or the
  /// inverse primary color in a dark theme.
  final Color? button;

  /// The background of options.
  final Color? option;

  /// The background of selected options. The default is the same as for [button].
  final Color? optionSelected;

  /// The color of the progress indicator in buttons.
  final Color? progressIndicatorColor;
}
