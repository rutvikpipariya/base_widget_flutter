// The built-in Material library is read here only to carry an older app's
// theme into this package's `material_ui` widgets.
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as legacy;
import 'package:material_ui/material_ui.dart';

/// Lets this package's `material_ui` widgets run inside an app that still
/// uses Flutter's built-in `package:flutter/material.dart`.
///
/// Such an app provides the built-in Material theme and localizations, which
/// `material_ui` widgets cannot see. When they are missing this copies the
/// app's colours and text theme across, supplies the localizations and adds a
/// transparent [Material] so buttons can draw ink. In an app that already
/// uses `material_ui` it returns [child] untouched.
class MaterialBridge extends StatelessWidget {
  /// Bridges [child] when the app uses the built-in Material library.
  const MaterialBridge({super.key, required this.child});

  /// The widgets to bridge.
  final Widget child;

  /// A built-in `Scaffold`, for an app that uses the built-in Material
  /// library, so its app bars, drawers, snack bars and `Scaffold.of` calls
  /// work exactly as they do on its other screens.
  static Widget legacyScaffold({
    required Widget body,
    PreferredSizeWidget? appBar,
    Color? backgroundColor,
    Widget? floatingActionButton,
    Widget? bottomNavigationBar,
    Widget? drawer,
    Widget? endDrawer,
    bool? resizeToAvoidBottomInset,
    bool extendBodyBehindAppBar = false,
    bool extendBody = false,
  }) => legacy.Scaffold(
    appBar: appBar,
    backgroundColor: backgroundColor,
    floatingActionButton: floatingActionButton,
    bottomNavigationBar: bottomNavigationBar,
    drawer: drawer,
    endDrawer: endDrawer,
    resizeToAvoidBottomInset: resizeToAvoidBottomInset,
    extendBodyBehindAppBar: extendBodyBehindAppBar,
    extendBody: extendBody,
    body: MaterialBridge(child: body),
  );

  /// Whether [context] is inside an app that uses the built-in Material
  /// library instead of `material_ui`.
  static bool isLegacy(BuildContext context) =>
      Localizations.of<MaterialLocalizations>(context, MaterialLocalizations) ==
          null &&
      Localizations.of<legacy.MaterialLocalizations>(
            context,
            legacy.MaterialLocalizations,
          ) !=
          null;

  @override
  Widget build(BuildContext context) {
    if (!isLegacy(context)) {
      return child;
    }

    final legacyTheme = legacy.Theme.of(context);
    final bridged = Material(type: .transparency, child: child);
    return Theme(
      data: _toModern(legacyTheme),
      child: Localizations.override(
        context: context,
        delegates: const <LocalizationsDelegate<dynamic>>[
          GlobalMaterialLocalizations.delegate,
          DefaultMaterialLocalizations.delegate,
        ],
        child: bridged,
      ),
    );
  }

  static ThemeData _toModern(legacy.ThemeData theme) {
    final scheme = theme.colorScheme;
    final text = theme.textTheme;
    return ThemeData(
      platform: theme.platform,
      visualDensity: VisualDensity(
        horizontal: theme.visualDensity.horizontal,
        vertical: theme.visualDensity.vertical,
      ),
      scaffoldBackgroundColor: theme.scaffoldBackgroundColor,
      colorScheme: ColorScheme(
        brightness: scheme.brightness,
        primary: scheme.primary,
        onPrimary: scheme.onPrimary,
        primaryContainer: scheme.primaryContainer,
        onPrimaryContainer: scheme.onPrimaryContainer,
        secondary: scheme.secondary,
        onSecondary: scheme.onSecondary,
        secondaryContainer: scheme.secondaryContainer,
        onSecondaryContainer: scheme.onSecondaryContainer,
        tertiary: scheme.tertiary,
        onTertiary: scheme.onTertiary,
        tertiaryContainer: scheme.tertiaryContainer,
        onTertiaryContainer: scheme.onTertiaryContainer,
        error: scheme.error,
        onError: scheme.onError,
        errorContainer: scheme.errorContainer,
        onErrorContainer: scheme.onErrorContainer,
        surface: scheme.surface,
        onSurface: scheme.onSurface,
        surfaceDim: scheme.surfaceDim,
        surfaceBright: scheme.surfaceBright,
        surfaceContainerLowest: scheme.surfaceContainerLowest,
        surfaceContainerLow: scheme.surfaceContainerLow,
        surfaceContainer: scheme.surfaceContainer,
        surfaceContainerHigh: scheme.surfaceContainerHigh,
        surfaceContainerHighest: scheme.surfaceContainerHighest,
        onSurfaceVariant: scheme.onSurfaceVariant,
        outline: scheme.outline,
        outlineVariant: scheme.outlineVariant,
        shadow: scheme.shadow,
        scrim: scheme.scrim,
        inverseSurface: scheme.inverseSurface,
        onInverseSurface: scheme.onInverseSurface,
        inversePrimary: scheme.inversePrimary,
        surfaceTint: scheme.surfaceTint,
      ),
      textTheme: TextTheme(
        displayLarge: text.displayLarge,
        displayMedium: text.displayMedium,
        displaySmall: text.displaySmall,
        headlineLarge: text.headlineLarge,
        headlineMedium: text.headlineMedium,
        headlineSmall: text.headlineSmall,
        titleLarge: text.titleLarge,
        titleMedium: text.titleMedium,
        titleSmall: text.titleSmall,
        bodyLarge: text.bodyLarge,
        bodyMedium: text.bodyMedium,
        bodySmall: text.bodySmall,
        labelLarge: text.labelLarge,
        labelMedium: text.labelMedium,
        labelSmall: text.labelSmall,
      ),
    );
  }
}
