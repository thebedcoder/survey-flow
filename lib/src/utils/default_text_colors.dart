import 'package:material_ui/material_ui.dart';
import 'package:survey_flow/survey_flow.dart';

/// [data] with a color in each text style that has none.
///
/// The color is black on a light background and white on a dark background.
/// [background] is the color behind the steps.
SurveyFlowThemeData withDefaultTextColors(
  SurveyFlowThemeData data, {
  required Color background,
}) {
  final SFTextStyles styles = data.textStyles;
  final Color? option = data.colors.option;
  final bool isDark = _isDark(background);
  final bool isOptionDark = option == null
      ? isDark
      : _isDark(Color.alphaBlend(option, background));
  final Color text = isDark ? Colors.white : Colors.black;

  return SurveyFlowThemeData(
    colors: data.colors,
    dimens: data.dimens,
    buttonStyles: data.buttonStyles,
    inputStyles: data.inputStyles,
    modalStyle: data.modalStyle,
    isModal: data.isModal,
    textStyles: SFTextStyles(
      title: _withColor(styles.title, text),
      titleTextAlign: styles.titleTextAlign,
      description: _withColor(styles.description, text),
      descriptionTextAlign: styles.descriptionTextAlign,
      primaryButton: styles.primaryButton,
      secondaryButton: _withColor(styles.secondaryButton, text),
      option: _withColor(
        styles.option,
        isOptionDark ? Colors.white : Colors.black,
      ),
      optionSelected: styles.optionSelected,
      optionDescription: _withColor(
        styles.optionDescription,
        isOptionDark ? const Color(0xffbdbdbd) : const Color(0xff616161),
      ),
      optionSelectedDescription: styles.optionSelectedDescription,
      textField: _withColor(styles.textField, text),
    ),
  );
}

bool _isDark(Color color) =>
    ThemeData.estimateBrightnessForColor(color) == Brightness.dark;

TextStyle _withColor(TextStyle style, Color color) =>
    style.color == null && style.foreground == null
    ? style.copyWith(color: color)
    : style;
