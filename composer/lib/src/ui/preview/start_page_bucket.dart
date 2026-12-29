import 'package:material_ui/material_ui.dart';

/// Makes a [PageView] start at [page].
///
/// A page view reads its first page from the nearest [PageStorage]. So the preview can open any
/// step, and the package needs no parameter for it.
class StartPageBucket extends PageStorageBucket {
  StartPageBucket(this.page);

  final int page;

  @override
  dynamic readState(BuildContext context, {Object? identifier}) {
    final Widget widget = context.widget;
    // the lists in a step are vertical
    return widget is Scrollable && widget.axis == Axis.horizontal
        ? page.toDouble()
        : null;
  }

  @override
  void writeState(BuildContext context, dynamic data, {Object? identifier}) {}
}
