import 'package:material_ui/material_ui.dart';
import 'package:survey_composer/src/ui/flow/flow_layout.dart';

/// Draws the lines of the conditions on the right of the step cards.
class FlowPainter extends CustomPainter {
  const FlowPainter({
    required this.layout,
    required this.cardRight,
    required this.selected,
    required this.color,
    required this.mutedColor,
  });

  final FlowLayout layout;
  final double cardRight;
  final int selected;
  final Color color;
  final Color mutedColor;

  @override
  void paint(Canvas canvas, Size size) {
    // the lines of the selected step are on top
    for (final bool active in [false, true]) {
      for (final FlowEdge edge in layout.edges) {
        if ((edge.from == selected || edge.to == selected) == active) {
          _line(canvas, edge, active);
        }
      }
    }
  }

  void _line(Canvas canvas, FlowEdge edge, bool active) {
    final Paint paint = Paint()
      ..color = active ? color : mutedColor
      ..strokeWidth = active ? 2 : 1.5
      ..style = PaintingStyle.stroke;
    final double x = cardRight + edge.offset;
    final double turn = edge.endY > edge.startY ? 6 : -6;
    canvas.drawPath(
      Path()
        ..moveTo(cardRight, edge.startY)
        ..lineTo(x - 6, edge.startY)
        ..quadraticBezierTo(x, edge.startY, x, edge.startY + turn)
        ..lineTo(x, edge.endY - turn)
        ..quadraticBezierTo(x, edge.endY, x - 6, edge.endY)
        ..lineTo(cardRight + 6, edge.endY),
      paint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(cardRight + 1, edge.endY)
        ..relativeLineTo(8, -5)
        ..relativeLineTo(0, 10)
        ..close(),
      paint..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(FlowPainter oldDelegate) => true;
}
