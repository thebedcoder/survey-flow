import 'package:material_ui/material_ui.dart';
import 'package:survey_flow/src/utils/fill_results.dart';
import 'package:survey_flow/survey_flow.dart';

/// Below this height, the buttons scroll with the step. It is for a text size
/// of 100% and grows with the text.
const double _minHeightForFixedFooter = 240.0;

/// Puts the title, the description and the content of a step above its buttons.
///
/// The part above [footer] scrolls when it is taller than the screen.
class StepLayout extends StatefulWidget {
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

  /// Stays visible while the other parts scroll, if the space is sufficient.
  final Widget? footer;

  @override
  State<StepLayout> createState() => _StepLayoutState();
}

class _StepLayoutState extends State<StepLayout> {
  // keeps the state of the buttons when the footer moves into the scroll view
  final GlobalKey _footerKey = GlobalKey();

  SurveyStep get step => widget.step;

  @override
  Widget build(BuildContext context) {
    final bool isModal = SurveyFlowTheme.of(context).theme.isModal;
    final double minHeight = MediaQuery.textScalerOf(context)
        .scale(_minHeightForFixedFooter);
    // built here, because the layout builders run in each frame of the keyboard
    final List<Widget> texts = _texts(context);
    return StepContainer(
      step: step,
      child: Padding(
        // a modal sheet does not move up for the keyboard
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final bool isFixed = constraints.maxHeight >= minHeight;
            return Column(
              mainAxisSize: isModal ? MainAxisSize.min : MainAxisSize.max,
              children: [
                Flexible(
                  fit: isModal ? FlexFit.loose : FlexFit.tight,
                  child: _scrollView(
                    context,
                    isModal,
                    texts,
                    showFooter: !isFixed,
                  ),
                ),
                if (isFixed) ?_footer(context, isModal),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _scrollView(
    BuildContext context,
    bool isModal,
    List<Widget> texts, {
    required bool showFooter,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        primary: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: isModal ? 0.0 : constraints.maxHeight,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            // the empty children center the text in the free space
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SizedBox.shrink(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [...texts, ?widget.content],
              ),
              if (widget.options != null)
                Padding(
                  padding: const EdgeInsets.only(top: 24.0),
                  child: widget.options,
                )
              else
                const SizedBox.shrink(),
              if (showFooter) ?_footer(context, isModal),
            ],
          ),
        ),
      ),
    );
  }

  Widget? _footer(BuildContext context, bool isModal) {
    if (widget.footer == null) {
      return null;
    }
    final double margin = widget.options != null
        ? SurveyFlowTheme.of(context).theme.dimens.optionsToButtonMargin
        : (isModal ? 24.0 : 12.0);
    return Padding(
      key: _footerKey,
      padding: EdgeInsets.only(top: margin),
      child: widget.footer,
    );
  }

  List<Widget> _texts(BuildContext context) {
    final SurveyFlowThemeData theme = SurveyFlowTheme.of(context).theme;
    return [
      Semantics(
        header: true,
        child: Text(
          fillResults(context, step.title),
          textAlign: theme.textStyles.titleTextAlign,
          style: theme.textStyles.title,
        ),
      ),
      if (step.description?.isNotEmpty == true)
        Padding(
          padding: EdgeInsets.only(top: theme.dimens.descriptionToTitleMargin),
          child: Text(
            fillResults(context, step.description!),
            textAlign: theme.textStyles.descriptionTextAlign,
            style: theme.textStyles.description,
          ),
        ),
    ];
  }
}
