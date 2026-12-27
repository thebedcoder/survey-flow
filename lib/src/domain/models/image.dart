import 'package:json_annotation/json_annotation.dart';

part 'image.g.dart';

/// An image, an SVG or a Lottie animation in a step.
@JsonSerializable()
class StepImage {
  const StepImage({
    required this.path,
    required this.source,
    required this.type,
    this.width,
    this.height,
    this.position,
    this.opacity = 1.0,
    this.semanticLabel,
  });

  /// An SVG image.
  const StepImage.svg(
    this.path, {
    required this.source,
    this.width,
    this.height,
    this.position,
    this.opacity = 1.0,
    this.semanticLabel,
  }) : type = StepImageType.svg;

  /// A bitmap image, for example PNG or JPEG.
  const StepImage.image(
    this.path, {
    required this.source,
    this.width,
    this.height,
    this.position,
    this.opacity = 1.0,
    this.semanticLabel,
  }) : type = StepImageType.image;

  /// A Lottie animation.
  const StepImage.lottie(
    this.path, {
    required this.source,
    this.width,
    this.height,
    this.position,
    this.opacity = 1.0,
    this.semanticLabel,
  }) : type = StepImageType.lottie;

  /// The asset path or the URL.
  final String path;

  /// Where the image comes from.
  @JsonKey(
    defaultValue: StepImageSource.network,
    unknownEnumValue: StepImageSource.network,
  )
  final StepImageSource source;

  /// The format of the image.
  @JsonKey(
    defaultValue: StepImageType.image,
    unknownEnumValue: StepImageType.image,
  )
  final StepImageType type;

  /// The width in logical pixels. A value of 1 or less is a fraction of the screen width.
  final double? width;

  /// The height in logical pixels.
  final double? height;

  /// From 0.0 (transparent) to 1.0 (opaque).
  final double opacity;

  /// Where to put a background image.
  final ImagePosition? position;

  /// What a screen reader says for this image.
  ///
  /// When it is null, the image is decoration and screen readers ignore it.
  final String? semanticLabel;

  Map<String, dynamic> toJson() => _$StepImageToJson(this);

  factory StepImage.fromJson(Map<String, dynamic> json) =>
      _$StepImageFromJson(json);
}

/// Where a [StepImage] comes from.
enum StepImageSource { local, network }

/// The format of a [StepImage].
enum StepImageType { image, svg, lottie }

/// The distance of a background image from each edge of the step.
@JsonSerializable()
class ImagePosition {
  const ImagePosition({
    this.left,
    this.top,
    this.right,
    this.bottom,
    this.fill = false,
  });

  /// Fills the step. An edge with no value has the distance zero.
  const ImagePosition.fill({this.left, this.top, this.right, this.bottom})
    : fill = true;

  /// The distance from the left edge.
  final double? left;

  /// The distance from the top edge.
  final double? top;

  /// The distance from the right edge.
  final double? right;

  /// The distance from the bottom edge.
  final double? bottom;

  /// True to fill the step.
  final bool fill;

  Map<String, dynamic> toJson() => _$ImagePositionToJson(this);

  factory ImagePosition.fromJson(Map<String, dynamic> json) =>
      _$ImagePositionFromJson(json);
}
