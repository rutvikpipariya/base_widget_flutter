/// A reusable [BaseWidget] that wraps `Scaffold` so every screen in an app
/// shares one consistent structure, plus the small pieces every app rebuilds
/// around it: [BaseStateView], [BaseFutureView], [BaseTextStyles],
/// [SvgImageWidget], the [HexColor] and [ColorToHex] extensions, root-level
/// defaults with [BaseConfig], responsive layout helpers, [SafeJson],
/// [BaseValidators] and ready-made API, preferences and location services.
///
/// Local notifications live in a separate library so this one stays
/// WebAssembly-compatible:
///
/// ```dart
/// import 'package:base_widget_flutter/notifications.dart';
/// ```
library;

export 'base/base_config.dart';
export 'base/base_future_view.dart';
export 'base/base_responsive.dart';
export 'base/base_state_view.dart';
export 'base/base_text_styles.dart';
export 'base/base_widget.dart';
export 'base/hex_color.dart';
export 'base/svg_image_widget.dart';
export 'service/base_api_client.dart';
export 'service/base_api_response.dart';
export 'service/base_location_service.dart';
export 'service/base_prefs.dart';
export 'utils/base_validators.dart';
export 'utils/safe_json.dart';
