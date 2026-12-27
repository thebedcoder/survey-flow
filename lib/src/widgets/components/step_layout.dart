import 'package:material_ui/material_ui.dart';
import 'package:survey_flow/survey_flow.dart';

/// Puts the title, the description and the content of a step above its buttons.
///
/// The part above [footer] scrolls when it is taller than the screen.
class StepLayout extends StatelessWidget {
  const StepLayout({
    super.key,
    required this.step,
    this.content,
    this.options,
    this.footer,
  });

  final SurveyStep step;

  /// Shown immediately below the description.
  final Widget? content;

  /// Shown at the bottom of the space above [footer].
  final Widget? options;

  /// Stays visible while the other parts scroll.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final SurveyFlowThemeData theme = SurveyFlowTheme.of(context).theme;
    final bool isModal = theme.isModal;
    return StepContainer(
      step: step,
      child: Column(
        mainAxisSize: isModal ? MainAxisSize.min : MainAxisSize.max,
        children: [
          Flexible(
            fit: isModal ? FlexFit.loose : FlexFit.tight,
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                primary: false,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: isModal ? 0.0 : constraints.maxHeight,
                  ),
                  child: _body(context),
                ),
              ),
            ),
          ),
          if (footer != null) ...[
            SizedBox(
              height: options != null
                  ? theme.dimens.optionItemsMargin
                  : (isModal ? 24.0 : 12.0),
            ),
            footer!,
          ],
        ],
      ),
    );
  }

  Widget _body(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      // the empty first and last children center the text in the free space
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const SizedBox.shrink(),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [..._texts(context), ?content],
        ),
        if (options != null)
          Padding(padding: const EdgeInsets.only(top: 24.0), child: options)
        else
          const SizedBox.shrink(),
      ],
    );
  }

  List<Widget> _texts(BuildContext context) {
    final SurveyFlowThemeData theme = SurveyFlowTheme.of(context).theme;
    return [
      Text(
        step.title,
        textAlign: theme.textStyles.titleTextAlign,
        style: theme.textStyles.title,
      ),
      if (step.description?.isNotEmpty == true)
        Padding(
          padding: EdgeInsets.only(top: theme.dimens.descriptionToTitleMargin),
          child: Text(
            step.description!,
            textAlign: theme.textStyles.descriptionTextAlign,
            style: theme.textStyles.description,
          ),
        ),
    ];
  }
}
