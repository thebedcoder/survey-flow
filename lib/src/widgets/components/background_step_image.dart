import 'package:material_ui/material_ui.dart';
import 'package:survey_flow/survey_flow.dart';

/// Shows a [StepImage] behind a step.
class BackgroundStepImage extends StatelessWidget {
  const BackgroundStepImage({super.key, required this.image});

  /// The image to show.
  final StepImage image;

  @override
  Widget build(BuildContext context) {
    if (image.position != null) {
      final ImagePosition position = image.position!;
      if (position.fill) {
        return Positioned.fill(
          left: position.left ?? 0.0,
          right: position.right ?? 0.0,
          top: position.top ?? 0.0,
          bottom: position.bottom ?? 0.0,
          child: StepImageWidget(image: image),
        );
      }
      return Positioned(
        left: position.left,
        right: position.right,
        top: position.top,
        bottom: position.bottom,
        child: StepImageWidget(image: image),
      );
    }
    return StepImageWidget(image: image);
  }
}
