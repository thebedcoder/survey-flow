part of 'survey_flow_theme.dart';

/// The field styles of a survey.
class SFInputStyles {
  const SFInputStyles({
    this.decorationBuilder,
    this.decoration,
    this.border = const OutlineInputBorder(),
    this.textAlign = TextAlign.center,
  });

  /// Builds a decoration for each step. Used before [decoration].
  final InputDecorationBuilder? decorationBuilder;

  /// One decoration for all fields.
  final InputDecoration? decoration;

  /// The border of the default decoration.
  final InputBorder? border;

  /// The alignment of the text in a field.
  final TextAlign textAlign;

  /// The decoration when no other decoration is set.
  static InputDecoration getDefaultInputDecoration(
    BuildContext context,
    SurveyRequestStep step,
  ) => InputDecoration(
    hintText: step.hint,
    hintStyle: SurveyFlowTheme.of(context).theme.textStyles.description
        .copyWith(
          color: textColorOn(
            fieldFill(context, const InputDecoration()),
            SurveyFlowTheme.of(context).theme.textStyles.description.color,
          )?.withValues(alpha: 0.5),
        ),
    contentPadding: EdgeInsets.symmetric(
      vertical: SurveyFlowTheme.of(context)
          .theme
          .dimens
          .textFieldVerticalPadding,
      horizontal: SurveyFlowTheme.of(context)
          .theme
          .dimens
          .textFieldHorizontalPadding,
    ),
    border: SurveyFlowTheme.of(context).theme.inputStyles.border,
  );
}
