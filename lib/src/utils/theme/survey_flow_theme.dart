import 'package:material_ui/material_ui.dart';
import 'package:survey_flow/src/utils/default_accent_color.dart';
import 'package:survey_flow/src/utils/default_text_colors.dart';
import 'package:survey_flow/survey_flow.dart';

part 'button_style.dart';
part 'colors.dart';
part 'dimens.dart';
part 'input_style.dart';
part 'modal_style.dart';
part 'text_style.dart';

/// The look of a survey.
class SurveyFlowThemeData {
  const SurveyFlowThemeData({
    this.colors = const SFColors(),
    this.dimens = const SFDimens(),
    this.textStyles = const SFTextStyles(),
    this.buttonStyles = const SFButtonStyles(),
    this.inputStyles = const SFInputStyles(),
    this.modalStyle = const SFModalStyle(),
    this.isModal = false,
  });

  /// The sizes and margins.
  final SFDimens dimens;

  /// The colors.
  final SFColors colors;

  /// The text styles.
  final SFTextStyles textStyles;

  /// The button styles.
  final SFButtonStyles buttonStyles;

  /// The field styles.
  final SFInputStyles inputStyles;

  /// The style of the modal sheet.
  final SFModalStyle modalStyle;

  /// True when the survey is in a modal sheet. Then a step is only as high as its content.
  final bool isModal;
}

/// Gives the theme of a survey to its steps.
class SurveyFlowTheme extends InheritedWidget {
  const SurveyFlowTheme({super.key, required this.theme, required super.child});

  /// The theme of the survey that contains [context].
  static SurveyFlowTheme of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<SurveyFlowTheme>()!;
  }

  /// The look of the survey.
  final SurveyFlowThemeData theme;

  @override
  bool updateShouldNotify(SurveyFlowTheme oldWidget) =>
      theme != oldWidget.theme;
}
