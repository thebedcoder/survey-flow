import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:survey_flow/survey_flow.dart';

/// [data] with a color in each text style that has none.
///
/// The color is black on a light background and white on a dark background.
/// [background] is the color behind the steps. It must be opaque.
SurveyFlowThemeData withDefaultTextColors(
  SurveyFlowThemeData data, {
  required Color background,
}) {
  final SFTextStyles styles = data.textStyles;
  final ButtonStyle? optionStyle = data.buttonStyles.selectOption;
  // the style of the options replaces their color
  final Color? option = optionStyle == null
      ? data.colors.option
      : optionStyle.backgroundColor?.resolve(const {});
  final Color? optionText = optionStyle?.foregroundColor?.resolve(const {});
  final Color optionBackground = option == null
      ? background
      : Color.alphaBlend(option, background);
  final Color text = DefaultTextColor(background);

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
        optionText ?? DefaultTextColor(optionBackground),
      ),
      optionSelected: styles.optionSelected,
      optionDescription: _withColor(
        styles.optionDescription,
        optionText ?? _mutedTextColor(optionBackground),
      ),
      optionSelectedDescription: styles.optionSelectedDescription,
      textField: _withColor(styles.textField, text),
    ),
  );
}

/// The color of a text style that has none: black or white, readable on
/// [background].
///
/// Its type shows that the app did not set the color, so that a widget with its
/// own background can use [on].
class DefaultTextColor extends Color {
  DefaultTextColor(this.background)
    : super(_isDark(background) ? 0xffffffff : 0xff000000);

  /// The color behind the text.
  final Color background;

  /// The default color on [fill], which is in front of [background].
  DefaultTextColor on(Color fill) =>
      DefaultTextColor(Color.alphaBlend(fill, background));
}

/// [color], or the default color on [fill] when the app did not set [color].
Color? textColorOn(Color? fill, Color? color) =>
    fill != null && color is DefaultTextColor ? color.on(fill) : color;

/// The fill of a field with [decoration], or null when it has none.
Color? fieldFill(BuildContext context, InputDecoration decoration) {
  final InputDecoration effective = decoration.applyDefaults(
    InputDecorationTheme.of(context),
  );
  if (effective.filled != true) {
    return null;
  }
  final ThemeData theme = Theme.of(context);
  final Color? fill =
      effective.fillColor ??
      // the default fill of Material 2 is almost transparent
      (theme.useMaterial3 ? theme.colorScheme.surfaceContainerHighest : null);
  return WidgetStateProperty.resolveAs<Color?>(fill, const {});
}

/// The background of an elevated button whose style has none.
Color elevatedButtonBackground(BuildContext context) {
  final ThemeData theme = Theme.of(context);
  return ElevatedButtonTheme.of(context).style?.backgroundColor
          ?.resolve(const {}) ??
      (theme.useMaterial3
          ? theme.colorScheme.surfaceContainerLow
          : theme.colorScheme.primary);
}

/// The contrast of text that WCAG level AA asks for.
const double _minContrast = 4.5;

double _contrast(Color a, Color b) {
  final double luminanceA = a.computeLuminance() + 0.05;
  final double luminanceB = b.computeLuminance() + 0.05;
  return max(luminanceA, luminanceB) / min(luminanceA, luminanceB);
}

/// True when white is easier to read on [color] than black.
bool _isDark(Color color) =>
    _contrast(Colors.white, color) > _contrast(Colors.black, color);

/// A gray for less important text, or the default color where the gray is
/// difficult to read.
Color _mutedTextColor(Color background) {
  final Color gray = _isDark(background)
      ? const Color(0xffbdbdbd)
      : const Color(0xff616161);
  return _contrast(gray, background) >= _minContrast
      ? gray
      : DefaultTextColor(background);
}

TextStyle _withColor(TextStyle style, Color color) =>
    style.color == null && style.foreground == null
    ? style.copyWith(color: color)
    : style;
