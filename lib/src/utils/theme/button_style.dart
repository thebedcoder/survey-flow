part of 'survey_flow_theme.dart';

/// The button styles of a survey.
class SFButtonStyles {
  const SFButtonStyles({
    this.primary,
    this.secondary,
    this.selectOption,
    this.buttonWidth = SFButtonWidth.full,
  });

  /// The style of primary buttons.
  final ButtonStyle? primary;

  /// The style of secondary buttons.
  final ButtonStyle? secondary;

  /// The style of options. It also replaces the color of a selected option.
  final ButtonStyle? selectOption;

  /// How wide the buttons are.
  final SFButtonWidth buttonWidth;

  /// The style of primary buttons when [primary] is null.
  static ButtonStyle getPrimaryDefault(BuildContext context) =>
      ElevatedButton.styleFrom(
        disabledForegroundColor: SurveyFlowTheme.of(context)
            .theme
            .textStyles
            .primaryButton
            .color
            ?.withValues(alpha: 0.5),
        foregroundColor: SurveyFlowTheme.of(context)
            .theme
            .textStyles
            .primaryButton
            .color,
        textStyle: SurveyFlowTheme.of(context).theme.textStyles.primaryButton,
        padding: EdgeInsets.symmetric(
          vertical: SurveyFlowTheme.of(context)
              .theme
              .dimens
              .buttonVerticalPadding,
          horizontal: SurveyFlowTheme.of(context)
              .theme
              .dimens
              .buttonHorizontalPadding,
        ),
        backgroundColor:
            SurveyFlowTheme.of(context).theme.colors.button ??
            defaultAccentColor(context),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
            SurveyFlowTheme.of(context).theme.dimens.buttonBorderRadius,
          ),
        ),
      );

  /// The style of secondary buttons when [secondary] is null.
  static ButtonStyle getSecondaryDefault(BuildContext context) =>
      TextButton.styleFrom(
        disabledForegroundColor: SurveyFlowTheme.of(context)
            .theme
            .textStyles
            .secondaryButton
            .color
            ?.withValues(alpha: 0.5),
        foregroundColor: SurveyFlowTheme.of(context)
            .theme
            .textStyles
            .secondaryButton
            .color,
        textStyle: SurveyFlowTheme.of(context).theme.textStyles.secondaryButton,
        padding: EdgeInsets.symmetric(
          vertical: SurveyFlowTheme.of(context)
              .theme
              .dimens
              .buttonVerticalPadding,
          horizontal: SurveyFlowTheme.of(context)
              .theme
              .dimens
              .buttonHorizontalPadding,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
            SurveyFlowTheme.of(context).theme.dimens.buttonBorderRadius,
          ),
        ),
      );

  /// The style of options when [selectOption] is null.
  static ButtonStyle getSelectOptionDefault(BuildContext context) =>
      OutlinedButton.styleFrom(
        disabledForegroundColor: SurveyFlowTheme.of(context)
            .theme
            .textStyles
            .option
            .color
            ?.withValues(alpha: 0.5),
        foregroundColor: SurveyFlowTheme.of(context)
            .theme
            .textStyles
            .option
            .color,
        textStyle: SurveyFlowTheme.of(context).theme.textStyles.option,
        padding: EdgeInsets.symmetric(
          vertical: SurveyFlowTheme.of(context)
              .theme
              .dimens
              .buttonVerticalPadding,
          horizontal: SurveyFlowTheme.of(context)
              .theme
              .dimens
              .buttonHorizontalPadding,
        ),
        backgroundColor: SurveyFlowTheme.of(context).theme.colors.option,
        disabledBackgroundColor: SurveyFlowTheme.of(context).theme.colors.option
            ?.withValues(alpha: 0.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
            SurveyFlowTheme.of(context).theme.dimens.buttonBorderRadius,
          ),
        ),
      );
}

/// How wide the buttons of a survey are.
enum SFButtonWidth { full, wrap }
