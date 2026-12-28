part of 'survey_flow_theme.dart';

/// The text styles of a survey.
///
/// A style with no color is black on a light background and white on a dark background.
/// An image behind a step has no effect on this color. When the image and the background are not
/// both light or both dark, set the colors of the text.
class SFTextStyles {
  const SFTextStyles({
    this.title = const TextStyle(
      fontWeight: FontWeight.w500,
      fontSize: 24.0,
      height: 30.0 / 24.0,
    ),
    this.titleTextAlign = TextAlign.center,
    this.description = const TextStyle(
      fontWeight: FontWeight.w400,
      fontSize: 16.0,
      height: 20.0 / 16.0,
    ),
    this.descriptionTextAlign = TextAlign.center,
    this.primaryButton = const TextStyle(
      fontWeight: FontWeight.w400,
      fontSize: 16.0,
      height: 1.0,
      color: Colors.white,
    ),
    this.secondaryButton = const TextStyle(
      fontWeight: FontWeight.w400,
      fontSize: 16.0,
      height: 1.0,
    ),
    this.option = const TextStyle(
      fontWeight: FontWeight.w400,
      fontSize: 16.0,
      height: 1.0,
    ),
    this.optionSelected = const TextStyle(
      fontWeight: FontWeight.w400,
      fontSize: 16.0,
      height: 1.0,
      color: Colors.white,
    ),
    this.optionDescription = const TextStyle(
      fontWeight: FontWeight.w400,
      fontSize: 12.0,
      height: 1.0,
    ),
    this.optionSelectedDescription = const TextStyle(
      fontWeight: FontWeight.w400,
      fontSize: 12.0,
      height: 1.0,
      color: Colors.white,
    ),
    this.textField = const TextStyle(
      fontWeight: FontWeight.w400,
      fontSize: 16.0,
      height: 20.0 / 16.0,
    ),
  });

  /// The title of a step.
  final TextStyle title;

  /// The alignment of the title.
  final TextAlign titleTextAlign;

  /// The description of a step.
  final TextStyle description;

  /// The alignment of the description.
  final TextAlign descriptionTextAlign;

  /// Primary buttons.
  final TextStyle primaryButton;

  /// Secondary buttons.
  final TextStyle secondaryButton;

  /// Options.
  final TextStyle option;

  /// Selected options.
  final TextStyle optionSelected;

  /// The description of an option.
  final TextStyle optionDescription;

  /// The description of a selected option.
  final TextStyle optionSelectedDescription;

  /// The text in a field.
  final TextStyle textField;
}
