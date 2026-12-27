import 'package:material_ui/material_ui.dart';
import 'package:survey_flow/src/utils/default_text_colors.dart';
import 'package:survey_flow/survey_flow.dart';

/// Gives [child] the theme of the survey, with default text colors that are
/// readable on [background].
class SurveySurface extends StatelessWidget {
  const SurveySurface({
    super.key,
    required this.data,
    required this.background,
    required this.child,
  });

  /// The theme as the app gave it.
  final SurveyFlowThemeData data;

  /// The color behind [child]. It must be opaque.
  final Color background;

  final Widget child;

  /// Builds a control that has its own background.
  ///
  /// [fill] is in front of the background of the survey. Null means that the
  /// control has no fill.
  static Widget on(
    BuildContext context, {
    required Color? fill,
    required WidgetBuilder builder,
  }) {
    final _SurfaceScope? scope = context
        .dependOnInheritedWidgetOfExactType<_SurfaceScope>();
    // an app can put its own theme around a step
    if (scope == null || SurveyFlowTheme.of(context).theme != scope.resolved) {
      return Builder(builder: builder);
    }
    return SurveySurface(
      data: scope.data,
      background: Color.alphaBlend(
        fill ?? Colors.transparent,
        scope.background,
      ),
      child: Builder(builder: builder),
    );
  }

  @override
  Widget build(BuildContext context) {
    final SurveyFlowThemeData resolved = withDefaultTextColors(
      data,
      background: background,
    );
    return _SurfaceScope(
      data: data,
      resolved: resolved,
      background: background,
      child: SurveyFlowTheme(theme: resolved, child: child),
    );
  }
}

class _SurfaceScope extends InheritedWidget {
  const _SurfaceScope({
    required this.data,
    required this.resolved,
    required this.background,
    required super.child,
  });

  final SurveyFlowThemeData data;
  final SurveyFlowThemeData resolved;
  final Color background;

  @override
  bool updateShouldNotify(_SurfaceScope oldWidget) =>
      resolved != oldWidget.resolved;
}
