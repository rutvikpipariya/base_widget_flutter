/// [BaseConfig]: app-wide defaults for every widget in this package, set
/// once at the root.
library;

import 'package:flutter/widgets.dart';

/// Builds the retry button of [BaseStateView]'s error state.
typedef BaseRetryButtonBuilder = Widget Function(
  BuildContext context,
  VoidCallback onRetry,
  String label,
);

/// Width limits used by [BaseResponsiveCenter] and
/// [BaseResponsiveScrollView].
@immutable
class BaseBreakpoints {
  /// Creates breakpoints. Every value is in logical pixels.
  const BaseBreakpoints({
    this.tablet = 600,
    this.formMaxWidth = 480,
    this.contentMaxWidth = 720,
  });

  /// Widths from this up count as a tablet layout.
  final double tablet;

  /// Maximum width of a form, used by [BaseResponsiveScrollView].
  final double formMaxWidth;

  /// Maximum width of lists and details, used by [BaseResponsiveCenter].
  final double contentMaxWidth;

  @override
  bool operator ==(Object other) =>
      other is BaseBreakpoints &&
      other.tablet == tablet &&
      other.formMaxWidth == formMaxWidth &&
      other.contentMaxWidth == contentMaxWidth;

  @override
  int get hashCode => Object.hash(tablet, formMaxWidth, contentMaxWidth);
}

/// App-wide defaults for this package's widgets, set once at the root.
///
/// Every option is optional. Anything you leave out keeps the built-in look,
/// and a value passed to a widget directly always wins over this:
///
/// ```dart
/// MaterialApp(
///   builder: (context, child) => BaseConfig(
///     loadingIndicator: const MySpinner(),
///     stateTitleStyle: AppTextStyles.title,
///     retryButtonBuilder: (context, onRetry, label) =>
///         MyButton(text: label, onPressed: onRetry),
///     child: child!,
///   ),
/// )
/// ```
///
/// Without a [BaseConfig] the widgets look exactly as they did before it
/// existed. A [BaseConfig] lower in the tree replaces one above it for its
/// subtree.
class BaseConfig extends InheritedWidget {
  /// Provides defaults to the widgets below [child].
  const BaseConfig({
    super.key,
    required super.child,
    this.loadingIndicator,
    this.stateTitleStyle,
    this.stateMessageStyle,
    this.stateIconColor,
    this.stateErrorIconColor,
    this.retryButtonBuilder,
    this.breakpoints = const BaseBreakpoints(),
  });

  /// Spinner used by [BaseWidget]'s overlay and [BaseStateView]'s loading
  /// state.
  final Widget? loadingIndicator;

  /// Title style of the empty and error states.
  final TextStyle? stateTitleStyle;

  /// Message style of the empty and error states.
  final TextStyle? stateMessageStyle;

  /// Icon colour of the empty state.
  final Color? stateIconColor;

  /// Icon colour of the error state.
  final Color? stateErrorIconColor;

  /// Builds the retry button of the error state.
  final BaseRetryButtonBuilder? retryButtonBuilder;

  /// Width limits for the responsive widgets.
  final BaseBreakpoints breakpoints;

  /// The nearest [BaseConfig] above [context], or null when there is none.
  static BaseConfig? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<BaseConfig>();

  @override
  bool updateShouldNotify(BaseConfig oldWidget) =>
      loadingIndicator != oldWidget.loadingIndicator ||
      stateTitleStyle != oldWidget.stateTitleStyle ||
      stateMessageStyle != oldWidget.stateMessageStyle ||
      stateIconColor != oldWidget.stateIconColor ||
      stateErrorIconColor != oldWidget.stateErrorIconColor ||
      retryButtonBuilder != oldWidget.retryButtonBuilder ||
      breakpoints != oldWidget.breakpoints;
}
