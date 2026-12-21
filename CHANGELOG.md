# Changelog

## 3.1.0

**No breaking changes.** Every addition is optional, and apps on 3.0 keep
working without changes.

**Compatibility**

* `flutter_local_notifications` now accepts `>=22.3.0 <24.0.0`, so apps
  already on 23.x can add this package. Apps on 22.x are unaffected.
* `geolocator` now accepts `^14.0.0` instead of `^14.0.2`, so apps pinned to
  an earlier 14.x release can add this package.

**New**

* `BaseConfig`: app-wide defaults set once at the root: loading indicator,
  empty and error text styles, icon colours, retry button and responsive
  breakpoints. Values passed to a widget directly still win.
* `BaseApiClient.shouldRefresh`: skip refresh and `onSessionExpired` for
  chosen requests, such as sign-in endpoints.
* `BaseApiClient.isSessionRevoked`: sign out without refreshing when the
  server reports a revoked session.
* `BaseApiClient.expireSessionOnce` and `resetSessionExpired()`: call
  `onSessionExpired` once for requests that fail together. Off by default.
* `BaseApiClient`: per-request `timeout` on `post`, `put` and `patch`,
  `onSendProgress`/`onReceiveProgress` on `put` and `patch`, and
  `receiveTimeout` on `postFormData`.
* `BaseApiResponse`: reads the common `{data, message, code, extra}`
  envelope from a dio `Response`. Never throws.
* `SafeJson`: `asString`, `asBool`, `asNum`, `asInt`, `asDouble`, `asMap`
  and `asList`, which return null instead of throwing.
* `BaseValidators`: `required`, `email` and `digits` form validators with
  custom messages.
* `BaseResponsiveCenter`, `BaseResponsiveScrollView` and `BaseBreakpoints`.
* `BaseWidget`: `extendBodyBehindAppBar`, `extendBody` and `background`.
* `BasePrefs.getStringOrNull`, `BasePrefs.removeByPrefix` and
  `BasePrefs.keys`.
* `BaseLocationService.getCurrentPositionOrNull`, which never throws.
* `SvgImageWidget.size`: width and height together for square icons.

## 3.0.0

**Upgrading from 2.x takes about five minutes.** Follow the
[step-by-step guide in the README](https://github.com/rutvikpipariya/base_widget_flutter#-upgrading-from-2x).

**Breaking changes**

* `BaseNotificationService` moved to its own import, so the main library now
  runs on the web with WebAssembly (WASM). If you use notifications, add:
  `import 'package:base_widget_flutter/notifications.dart';`
* The package now uses Flutter's new
  [`material_ui`](https://pub.dev/packages/material_ui) package instead of the
  deprecated built-in `package:flutter/material.dart`. Apps that still use the
  built-in Material library keep working: `BaseWidget`, `BaseStateView` and
  `BaseFutureView` detect it and bring your theme, localizations and snack
  bars across automatically.
* Needs Flutter 3.47 or newer and Dart 3.13 or newer.
* `flutter_local_notifications` now needs `^22.3.0` (for
  `openSettings()`). It stays on 22.x on purpose: 23.x would force every
  Android app to raise `compileSdk` to 37, even apps that never show a
  notification.

**New**

* `BaseFutureView`: give it a function that loads data and it shows the
  loading spinner, the empty message, the error with a retry button, or your
  content by itself. It has pull-to-refresh, reloads when `loadKey` changes
  (search, filters), ignores answers that arrive after a newer load has
  started, and keeps the old data when a refresh fails.
* `BaseStateView.onRefresh`: pull-to-refresh that also works in the empty and
  error states, so users can pull an empty list to check again.
* `BaseStateMessage`: the icon, title, message and button layout of the
  built-in empty and error states, for building your own custom states.
* `BaseApiClient` token refresh: `onTokenRefresh` renews an expired token
  after a `401` and resends the request once. Requests that fail together
  share one refresh. `onSessionExpired` runs when the session cannot be renewed,
  so you can sign the user out.
* `BaseApiClient` retries: `maxRetries` and `retryDelay` resend GET, HEAD,
  PUT and DELETE requests after timeouts, connection errors and
  `502`/`503`/`504`. POST and PATCH are never retried.
* `BaseWidget.onPopBlocked`: runs when the user presses back while `canPop`
  is `false`, for a "Discard changes?" prompt.
* `Color.toHex()`: the opposite of `'#1364FF'.toColor()`.
* `BasePrefs.getJson` and `BasePrefs.setJson`: store a small JSON object, such
  as user settings, in one call. A corrupt value reads back as `null` instead
  of crashing.
* `BaseNotificationService.openSettings()`: opens the system page where the
  user can turn notifications back on.

**Docs and housekeeping**

* README rewritten for beginners: a 5-minute quick start, an
  "I want to… → use this" table, copy-paste recipes and a troubleshooting
  section.
* The example app has a new **Auto load** tab and a "Discard changes?" demo.
* Code uses Dart dot shorthands (`.center` instead of
  `MainAxisAlignment.center`), applied with
  [`dot_shorthand`](https://pub.dev/packages/dot_shorthand).

## 2.1.0

**New**

* `BaseStateView` — one widget for the loading, empty, error and content
  states of a screen, with a cross-fade, a retry button and builders to
  replace any state.
* `BaseWidget.loadingMessage` shows text under the loading indicator.
* `BaseWidget.loadingBlur` blurs the screen behind the loading overlay.
* `BaseWidget.loadingBarrierColor` customises the overlay colour.
* `BaseWidget.onRefresh` adds pull-to-refresh.
* The loading overlay now fades in and out.

**Docs**

* README redesign with a banner, animated demo and screenshots.
* The example app is now a three-tab showcase.
* Every library has dartdoc.

## 2.0.0

**Breaking changes**

* `BaseWidget` no longer forces a white background. `backgroundColor` is now a
  parameter and defaults to `null`, so the screen follows
  `ThemeData.scaffoldBackgroundColor` and dark mode works. Pass
  `backgroundColor: Colors.white` to keep the old look.
* `canPop` is now actually wired to a `PopScope` instead of being ignored, and
  its default changed from `false` to `true` (which matches the behaviour you
  were really getting). Pass `canPop: false` to block back navigation.

**New**

* `BaseTextStyles` — configure one font (`fontFamily`, `fontSize`, `color`,
  `height`, `letterSpacing`) and read back all nine weights, `thin` through
  `black`. Set `BaseTextStyles.instance` once at start-up, or hold your own
  instance for a second typeface.
* `HexColor` extension on `String` — `'#1364FF'.toColor()` and
  `tryToColor()`, accepting 3, 4, 6 or 8 digits in `AARRGGBB` order.
* `SvgImageWidget` — an `SvgPicture.asset` that takes a plain `Color` instead
  of a `ColorFilter`, with `semanticsLabel` for screen readers.
* `BaseApiClient` — a configured `Dio` with bearer auth via `tokenProvider`,
  a reference-counted `onLoadingChanged` signal, pluggable logging and
  per-request `authenticated` / `showLoader` flags.
* `BaseLocationService` — permission handling plus `getCurrentPosition`,
  returning a `LocationResult` that says *why* a read failed.
* `BaseNotificationService` — local notifications with a configurable icon
  and channel, deferred permission prompts and tap payloads.
* `BasePrefs` — synchronous `SharedPreferences` after a one-time `init()`,
  with non-null defaults on every getter.
* `isLoading` covers the body with a barrier and a progress indicator, with
  `loadingIndicator` to replace the default spinner.
* `dismissKeyboardOnTap` unfocuses the current field on an outside tap.
* `safeArea` wraps the body in a `SafeArea`.
* Forwards `floatingActionButton`, `bottomNavigationBar`, `drawer`,
  `endDrawer` and `resizeToAvoidBottomInset` to the underlying `Scaffold`.

**Fixes and housekeeping**

* Removed the invalid `flutter: platforms:` block from `pubspec.yaml`, which
  Flutter 3.44 rejects for a non-plugin package.
* Lowered the Dart SDK constraint from `^3.11.4` to `^3.9.0`, the floor
  `flutter_svg` requires.
* Added dependencies on `flutter_svg`, `dio`, `geolocator`,
  `flutter_local_notifications` and `shared_preferences`. The last three are
  native plugins needing per-platform setup, and
  `flutter_local_notifications` is not WASM-ready, so the package no longer
  carries the `is:wasm-ready` tag.
* Added an example app, a widget test suite and dartdoc comments on the whole
  public API.

## 1.0.4

* Stable release of base_widget_flutter package
* Added reusable base widgets for faster UI development
* Improved code structure and maintainability
* Updated dependencies and SDK constraints
* Minor bug fixes and performance improvements

## 1.0.3

* Rewrote the package description.
* Fixed the malformed `homepage` URL.

## 1.0.2

* Maintenance release.

## 1.0.1

* Maintenance release.

## 0.0.1

* Initial release.
