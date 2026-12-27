import 'package:flutter/foundation.dart';

/// True when the survey must use Cupertino controls.
///
/// The web always uses Material controls.
bool get usesCupertino =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS);
