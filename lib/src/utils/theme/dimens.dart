part of 'survey_flow_theme.dart';

/// The sizes and margins of a survey.
class SFDimens {
  const SFDimens({
    this.horizontalPadding = 16.0,
    this.verticalPadding = 24.0,
    this.textFieldHorizontalPadding = 8.0,
    this.textFieldVerticalPadding = 16.0,
    this.buttonBorderRadius = 8.0,
    this.buttonVerticalPadding = 12.0,
    this.buttonHorizontalPadding = 16.0,
    this.optionItemsMargin = 12.0,
    this.optionsToButtonMargin = 12.0,
    this.descriptionToTitleMargin = 12.0,
  });

  /// Between the step and the left and right edges.
  final double horizontalPadding;

  /// Between the step and the top and bottom edges.
  final double verticalPadding;

  /// Above and below the text in a field.
  final double textFieldVerticalPadding;

  /// Left and right of the text in a field.
  final double textFieldHorizontalPadding;

  /// The corner radius of buttons and options.
  final double buttonBorderRadius;

  /// Above and below the text in a button.
  final double buttonVerticalPadding;

  /// Left and right of the text in a button.
  final double buttonHorizontalPadding;

  /// Between two options.
  final double optionItemsMargin;

  /// Between the options and the button.
  final double optionsToButtonMargin;

  /// Between the title and the description.
  final double descriptionToTitleMargin;
}
