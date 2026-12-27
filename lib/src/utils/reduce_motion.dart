import 'package:flutter/widgets.dart';

/// True when the user asked the system for fewer animations.
///
/// Android reports this as `disableAnimations`, and iOS as `reduceMotion`.
bool reducesMotion(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context) ||
    View.of(context).platformDispatcher.accessibilityFeatures.reduceMotion;
