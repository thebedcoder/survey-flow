import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lottie/lottie.dart';
import 'package:survey_flow/src/utils/reduce_motion.dart';
import 'package:survey_flow/survey_flow.dart';

/// Shows a [StepImage].
class StepImageWidget extends StatelessWidget {
  const StepImageWidget({super.key, required this.image});

  /// The image to show.
  final StepImage image;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: image.semanticLabel != null,
      label: image.semanticLabel,
      child: ExcludeSemantics(
        child: Opacity(opacity: image.opacity, child: _getImage(context)),
      ),
    );
  }

  Widget _getImage(BuildContext context) {
    switch (image.type) {
      case StepImageType.image:
        return _image(context);
      case StepImageType.svg:
        return _svg(context);
      case StepImageType.lottie:
        return _lottie(context);
    }
  }

  double? _getWidth(BuildContext context) {
    if (image.width == null) {
      return null;
    }
    if (image.width! <= 1) {
      return MediaQuery.of(context).size.width * image.width!;
    }
    return image.width;
  }

  Widget _svg(BuildContext context) {
    switch (image.source) {
      case StepImageSource.local:
        return SvgPicture.asset(
          image.path,
          width: _getWidth(context),
          height: image.height,
          fit: BoxFit.fitWidth,
        );
      case StepImageSource.network:
        return SvgPicture.network(
          image.path,
          width: _getWidth(context),
          height: image.height,
          fit: BoxFit.fitWidth,
        );
    }
  }

  Widget _image(BuildContext context) {
    switch (image.source) {
      case StepImageSource.local:
        return Image.asset(
          image.path,
          width: _getWidth(context),
          height: image.height,
          fit: BoxFit.fitWidth,
        );
      case StepImageSource.network:
        return Image.network(
          image.path,
          width: _getWidth(context),
          height: image.height,
          fit: BoxFit.fitWidth,
        );
    }
  }

  Widget _lottie(BuildContext context) {
    // with Reduce Motion, show the last frame
    final Animation<double>? controller = reducesMotion(context)
        ? kAlwaysCompleteAnimation
        : null;
    switch (image.source) {
      case StepImageSource.local:
        return LottieBuilder.asset(
          image.path,
          controller: controller,
          width: _getWidth(context),
          height: image.height,
          fit: BoxFit.fitWidth,
        );
      case StepImageSource.network:
        return LottieBuilder.network(
          image.path,
          controller: controller,
          width: _getWidth(context),
          height: image.height,
          fit: BoxFit.fitWidth,
        );
    }
  }
}
