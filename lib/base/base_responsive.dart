/// [BaseResponsiveCenter] and [BaseResponsiveScrollView]: keep content
/// readable on tablets without changing the phone layout.
library;

import 'package:base_widget_flutter/base/base_config.dart';
import 'package:flutter/widgets.dart';

/// Caps [child]'s width and centres it, keeping it out of side insets such
/// as a notch in landscape.
///
/// On a phone narrower than [maxWidth] nothing changes. On a tablet the
/// content stops stretching edge to edge:
///
/// ```dart
/// BaseResponsiveCenter(child: ListView(children: items))
/// ```
///
/// [maxWidth] defaults to [BaseBreakpoints.contentMaxWidth] from the nearest
/// [BaseConfig], or 720.
class BaseResponsiveCenter extends StatelessWidget {
  /// Caps [child] at [maxWidth].
  const BaseResponsiveCenter({super.key, required this.child, this.maxWidth});

  /// The content.
  final Widget child;

  /// Maximum width in logical pixels.
  final double? maxWidth;

  @override
  Widget build(BuildContext context) {
    final width =
        maxWidth ??
        (BaseConfig.maybeOf(context)?.breakpoints ?? const BaseBreakpoints())
            .contentMaxWidth;
    return SafeArea(
      top: false,
      bottom: false,
      child: Align(
        alignment: .topCenter,
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: width),
          child: child,
        ),
      ),
    );
  }
}

/// A [SingleChildScrollView] for forms: full width and top-aligned on a
/// phone, capped and vertically centred on a tablet.
///
/// ```dart
/// BaseResponsiveScrollView(child: Form(child: fields))
/// ```
///
/// [maxWidth] defaults to [BaseBreakpoints.formMaxWidth] and the tablet
/// width to [BaseBreakpoints.tablet], from the nearest [BaseConfig] or the
/// built-in 480 and 600.
class BaseResponsiveScrollView extends StatelessWidget {
  /// Scrolls [child], capped at [maxWidth].
  const BaseResponsiveScrollView({
    super.key,
    required this.child,
    this.maxWidth,
  });

  /// The form.
  final Widget child;

  /// Maximum width in logical pixels.
  final double? maxWidth;

  @override
  Widget build(BuildContext context) {
    final breakpoints =
        BaseConfig.maybeOf(context)?.breakpoints ?? const BaseBreakpoints();
    final width = maxWidth ?? breakpoints.formMaxWidth;
    return SafeArea(
      top: false,
      bottom: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isLarge = constraints.maxWidth >= breakpoints.tablet;
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: isLarge ? constraints.maxHeight : 0,
              ),
              child: Align(
                alignment: isLarge ? .center : .topCenter,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: width),
                  child: child,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
