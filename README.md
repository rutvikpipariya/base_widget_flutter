<p align="center">
  <img src="https://raw.githubusercontent.com/rutvikpipariya/base_widget_flutter/main/screenshots/banner.png" alt="base_widget_flutter: one base widget for every Flutter screen" width="100%">
</p>

<p align="center">
  <a href="https://pub.dev/packages/base_widget_flutter"><img src="https://img.shields.io/pub/v/base_widget_flutter.svg?label=pub.dev&color=0175C2" alt="pub version"></a>
  <a href="https://pub.dev/packages/base_widget_flutter/score"><img src="https://img.shields.io/pub/likes/base_widget_flutter?color=ff4f8b" alt="pub likes"></a>
  <a href="https://pub.dev/packages/base_widget_flutter/score"><img src="https://img.shields.io/pub/points/base_widget_flutter?color=2ea44f" alt="pub points"></a>
  <a href="https://pub.dev/packages/base_widget_flutter"><img src="https://img.shields.io/pub/dm/base_widget_flutter?color=8a2be2" alt="downloads"></a>
  <img src="https://img.shields.io/badge/platform-Android%20%7C%20iOS%20%7C%20Web%20%7C%20Desktop-02569B?logo=flutter" alt="platforms">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="MIT license"></a>
</p>

<h3 align="center">Stop rebuilding the same screen boilerplate.<br>Loading overlays, automatic loading / empty / error states, pull-to-refresh, an API client with token refresh, and more, in one package.</h3>

<p align="center">
  <a href="#-quick-start-5-minutes">Quick start</a> ·
  <a href="#-i-want-to">I want to…</a> ·
  <a href="#-basefutureview">BaseFutureView</a> ·
  <a href="#-baseapiclient">BaseApiClient</a> ·
  <a href="#-upgrading-from-2x">Upgrading</a> ·
  <a href="#-troubleshooting">Troubleshooting</a>
</p>

## 👋 In plain words

Almost every screen in an app has to do the same few things: show a spinner
while something loads, show a friendly message when there is nothing to show,
show an error with a **Try again** button when the internet fails, and let the
user pull down to refresh.

Writing that by hand on every screen is slow and easy to get wrong.
**base_widget_flutter gives you ready-made building blocks for all of it**, so
a new screen is a few lines of code instead of a hundred.

It is made for everyone: if you are new to Flutter, copy the examples below
and they will work as they are; if you are experienced, every piece is small,
optional and stays out of your way.

## 🎬 See it in action

<table>
  <tr>
    <td align="center"><img src="https://raw.githubusercontent.com/rutvikpipariya/base_widget_flutter/main/screenshots/demo/states.gif" width="230" alt="BaseStateView"><br><sub><b>Loading, empty, error, content</b><br><code>BaseFutureView</code> / <code>BaseStateView</code></sub></td>
    <td align="center"><img src="https://raw.githubusercontent.com/rutvikpipariya/base_widget_flutter/main/screenshots/demo/overlay.gif" width="230" alt="Loading overlay"><br><sub><b>Blurred loading overlay</b><br><code>isLoading</code> + <code>loadingBlur</code></sub></td>
    <td align="center"><img src="https://raw.githubusercontent.com/rutvikpipariya/base_widget_flutter/main/screenshots/states.png" width="230" alt="Orders list"><br><sub><b>Pull-to-refresh</b><br><code>onRefresh</code></sub></td>
  </tr>
</table>

## 🆕 What's new in 3.1

Everything in 3.1 is **optional and additive**: apps on 3.0 keep working
without changing a line.

* **`BaseConfig`**: set your spinner, retry button, text styles and icon
  colours **once** at the root, and every `BaseWidget`, `BaseStateView` and
  `BaseFutureView` matches your design. [See below](#-baseconfig).
* **Token refresh that fits your backend**: `shouldRefresh` (skip sign-in
  endpoints), `isSessionRevoked` (sign out without refreshing) and
  `expireSessionOnce` (sign out once, not once per failed request).
  [See below](#fit-the-refresh-to-your-backend).
* **`BaseApiResponse`**: read the common `{data, message, code}` envelope
  safely from any response.
* **`SafeJson`** and **`BaseValidators`**: crash-free JSON reading and
  ready-made form validators.
* **`BaseResponsiveCenter`** and **`BaseResponsiveScrollView`**: content that
  stops stretching on tablets.
* `BaseWidget`: `extendBodyBehindAppBar`, `extendBody` and `background`.
* Per-request `timeout` on `post`, `put` and `patch`; `receiveTimeout` on
  `postFormData`.
* `BasePrefs.getStringOrNull`, `removeByPrefix` and `keys`.
* `BaseLocationService.getCurrentPositionOrNull`, which never throws.
* `SvgImageWidget(size: 24)` for square icons.
* Works with `flutter_local_notifications` 22.x **and** 23.x, so it no longer
  clashes with apps already on 23.

## 🆕 What's new in 3.0

* **`BaseFutureView`**: give it a function that loads your data and it
  handles loading, empty, error, retry and pull-to-refresh by itself.
  [See below](#-basefutureview).
* **Automatic token refresh** in `BaseApiClient`: when the login token
  expires, it gets a new one and repeats the request. The user never notices.
* **Automatic retries** for flaky networks.
* **"Discard changes?" prompts** with `BaseWidget(onPopBlocked: ...)`.
* **Pull-to-refresh on empty and error screens**, not just on lists.
* **Runs on the web with WebAssembly (WASM)**, and uses Flutter's new
  `material_ui` package.
* Small helpers: `Color.toHex()`, `BasePrefs.getJson/setJson`,
  `BaseNotificationService.openSettings()`.

Coming from 2.x? Read [Upgrading from 2.x](#-upgrading-from-2x). It takes
about five minutes.

## 🧭 I want to…

| I want to… | Use | Jump to |
| --- | --- | --- |
| Give every screen the same basic layout | `BaseWidget` | [BaseWidget](#-basewidget) |
| Block the screen with a spinner while saving | `BaseWidget(isLoading: true)` | [BaseWidget](#-basewidget) |
| Ask "Discard changes?" when the user presses back | `BaseWidget(canPop: false, onPopBlocked: ...)` | [BaseWidget](#-basewidget) |
| Load a list from the internet and show loading / empty / error by itself | `BaseFutureView` | [BaseFutureView](#-basefutureview) |
| Show loading / empty / error myself, from my own state (Bloc, Provider, Riverpod…) | `BaseStateView` | [BaseStateView](#-basestateview) |
| Let users pull down to refresh | `onRefresh` (or `BaseFutureView`, on by default) | [BaseFutureView](#-basefutureview) |
| Call my server's API with a login token | `BaseApiClient` | [BaseApiClient](#-baseapiclient) |
| Get a new token automatically when the old one expires | `BaseApiClient(onTokenRefresh: ...)` | [Token refresh](#automatic-token-refresh) |
| Save small settings on the phone (dark mode on, onboarding seen…) | `BasePrefs` | [BasePrefs](#-baseprefs) |
| Use one font everywhere in 9 weights | `BaseTextStyles` | [BaseTextStyles](#-basetextstyles) |
| Turn `'#1364FF'` into a colour, or a colour into `'#1364FF'` | `toColor()` / `toHex()` | [Hex colours](#-hex-colours) |
| Show an SVG icon in any colour | `SvgImageWidget` | [SvgImageWidget](#-svgimagewidget) |
| Get the user's location, with a clear reason when it fails | `BaseLocationService` | [Location](#-baselocationservice) |
| Show a notification on the phone | `BaseNotificationService` | [Notifications](#-basenotificationservice) |
| Make every widget here match my app's design, set once | `BaseConfig` | [BaseConfig](#-baseconfig) |
| Stop content stretching edge to edge on tablets | `BaseResponsiveCenter` / `BaseResponsiveScrollView` | [Responsive layout](#-responsive-layout) |
| Read JSON without `as` casts that crash | `SafeJson` | [SafeJson](#-safejson-and-baseapiresponse) |
| Read `{data, message, code}` from my API | `BaseApiResponse` | [BaseApiResponse](#-safejson-and-baseapiresponse) |
| Check an email, a phone number or a required field | `BaseValidators` | [BaseValidators](#-basevalidators) |

## 🚀 Quick start (5 minutes)

**1. Add the package.** In a terminal, inside your Flutter project:

```bash
flutter pub add base_widget_flutter
```

This adds `base_widget_flutter: ^3.1.0` under `dependencies:` in your
`pubspec.yaml`.

**2. Import it** at the top of any Dart file where you want to use it:

```dart
import 'package:base_widget_flutter/base_widget_flutter.dart';
```

**3. Build a screen.** Replace `Scaffold` with `BaseWidget`:

```dart
import 'package:base_widget_flutter/base_widget_flutter.dart';
import 'package:material_ui/material_ui.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseWidget(
      bodyAppBar: AppBar(title: const Text('Home')),
      body: const Center(child: Text('Hello World')),
    );
  }
}
```

That's it. Everything else in this guide is optional: use only the pieces you
need.

### Android setup

The package includes a notifications plugin that needs **core library
desugaring** on Android, even if you never show a notification. Without it
the build stops with *"requires core library desugaring to be enabled"*.
Add these lines to `android/app/build.gradle.kts`:

```kotlin
android {
    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        // keep your existing sourceCompatibility / targetCompatibility lines
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
}
```

iOS, web and desktop need no extra setup.

> **Using `package:flutter/material.dart`?** That works too. Since Flutter
> 3.47, Material lives in the separate
> [`material_ui`](https://pub.dev/packages/material_ui) package, and this
> package uses it. If your app still imports `package:flutter/material.dart`,
> this package detects it and adapts automatically. When you are ready to
> move your app over, run
> `dart fix --apply --code=migrate_design_widgets`.

## 🧱 BaseWidget

**What it does:** it is a `Scaffold` (the basic page layout in Flutter) with
the extras every screen needs built in: a loading overlay, pull-to-refresh,
hiding the keyboard, a safe area and control over the back button.

Before, every screen repeated this:

```dart
PopScope(
  canPop: !_saving,
  child: Scaffold(
    appBar: AppBar(title: const Text('Profile')),
    body: GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Stack(
        children: [
          SafeArea(child: ProfileForm(onSubmit: _save)),
          if (_saving) ...[
            const ModalBarrier(dismissible: false, color: Colors.black54),
            const Center(child: CircularProgressIndicator()),
          ],
        ],
      ),
    ),
  ),
)
```

After:

```dart
BaseWidget(
  bodyAppBar: AppBar(title: const Text('Profile')),
  isLoading: _saving,
  loadingMessage: 'Saving…',
  canPop: !_saving,
  dismissKeyboardOnTap: true,
  safeArea: true,
  body: ProfileForm(onSubmit: _save),
)
```

### Recipes

**Block the screen while saving**, with a message and a soft blur:

```dart
BaseWidget(
  isLoading: _isSaving,          // true = show the overlay
  loadingMessage: 'Saving profile…',
  loadingBlur: 6,                // 0 = no blur; 4–8 looks nice
  body: ProfileForm(onSubmit: _save),
)
```

**Ask before leaving a form with unsaved changes:**

```dart
BaseWidget(
  canPop: !_hasChanges,          // false = the back button is blocked…
  onPopBlocked: () async {       // …and this runs instead
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard changes?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep editing'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if (leave == true && context.mounted) {
      setState(() => _hasChanges = false);
      Navigator.pop(context);
    }
  },
  body: EditForm(onChanged: () => setState(() => _hasChanges = true)),
)
```

**Pull down to refresh** a list:

```dart
BaseWidget(
  onRefresh: _reload,            // a function that returns a Future
  body: ListView(
    physics: const AlwaysScrollableScrollPhysics(), // lets short lists be pulled
    children: [...],
  ),
)
```

### All BaseWidget options

| Option | What it does | Default |
| --- | --- | --- |
| `body` | **Required.** The main content of the screen. | — |
| `bodyAppBar` | The bar at the top, e.g. `AppBar(title: Text('Home'))`. | none |
| `isLoading` | `true` covers the screen with a spinner so it can't be tapped. | `false` |
| `loadingMessage` | Text under the spinner, e.g. `'Saving…'`. | none |
| `loadingBlur` | Blurs the screen behind the spinner. Try `6`. | `0` |
| `loadingIndicator` | Your own widget instead of the spinner. | spinner |
| `loadingBarrierColor` | Colour of the dark layer behind the spinner. | `black54` (`black26` with blur) |
| `canPop` | `false` blocks the back button and back gesture. | `true` |
| `onPopBlocked` | Runs when the user presses back while `canPop` is `false`. | none |
| `onRefresh` | Turns on pull-to-refresh. `body` must be scrollable. | none |
| `dismissKeyboardOnTap` | Tapping outside a text field hides the keyboard. | `false` |
| `safeArea` | Keeps content away from the notch and system bars. | `false` |
| `backgroundColor` | Page colour. Leave empty to follow your theme (dark mode). | theme |
| `floatingActionButton`, `bottomNavigationBar`, `drawer`, `endDrawer`, `resizeToAvoidBottomInset` | Passed straight to the `Scaffold`. | — |

## ⚡ BaseFutureView

**What it does:** you give it **one function that loads your data**. It
shows a spinner while loading, then either your content, a friendly "nothing
here" message, or an error with a **Try again** button. Pull-to-refresh is
on by default.

**Use it for:** any screen that shows data from the internet or a database,
e.g. a list of orders, a profile or search results.

```dart
BaseFutureView<List<Order>>(
  load: () => api.fetchOrders(),          // 1. how to get the data
  builder: (context, orders) => ListView( // 2. how to show it
    physics: const AlwaysScrollableScrollPhysics(),
    children: [for (final order in orders) OrderTile(order)],
  ),
  emptyTitle: 'No orders yet',            // 3. optional: friendly texts
  emptyMessage: 'Your orders will show up here.',
  errorMessage: (_) => 'Could not load your orders.',
)
```

You don't write any `isLoading`, `try/catch` or `setState` yourself.

### Recipes

**Reload when a search or filter changes.** Pass the value as `loadKey`.
Each time it changes, the data loads again. If the user types quickly, only
the newest result is shown, never an old one arriving late.

```dart
BaseFutureView<List<Product>>(
  loadKey: _searchText,
  load: () => api.searchProducts(_searchText),
  builder: (context, products) => ProductGrid(products),
)
```

**Reload from a button**, e.g. after adding a new item:

```dart
final _ordersKey = GlobalKey<BaseFutureViewState<List<Order>>>();

BaseFutureView<List<Order>>(key: _ordersKey, load: ..., builder: ...);

// later, e.g. after saving:
_ordersKey.currentState?.reload();
```

**Decide yourself what "empty" means.** By default, `null`, an empty list,
an empty map and an empty text count as empty. For anything else:

```dart
BaseFutureView<Cart>(
  load: api.fetchCart,
  isEmpty: (cart) => cart.items.isEmpty,
  builder: (context, cart) => CartView(cart),
)
```

**Log errors or show a snack bar** with `onError`:

```dart
onError: (error, stackTrace) => debugPrint('Orders failed: $error'),
```

When a pull-to-refresh fails, the screen keeps showing the data it already had
instead of switching to an error page, and `onError` still runs. Set
`keepDataOnRefreshError: false` to show the error page instead.

### All BaseFutureView options

| Option | What it does | Default |
| --- | --- | --- |
| `load` | **Required.** Function that returns a `Future` with your data. | — |
| `builder` | **Required.** Builds your content from the data. | — |
| `loadKey` | Loads again whenever this value changes. | none |
| `isEmpty` | Decides whether the data counts as empty. | null / empty list, map or text |
| `errorMessage` | Turns an error into the text shown to the user. | no text |
| `refreshable` | Pull-to-refresh on or off. | `true` |
| `keepDataOnRefreshError` | Keep showing old data when a refresh fails. | `true` |
| `onError` | Called with every error, e.g. for logging. | none |
| `emptyIcon` / `emptyTitle` / `emptyMessage` | Look of the empty state. | inbox, `'Nothing here yet'`, none |
| `errorIcon` / `errorTitle` / `retryLabel` | Look of the error state. | cloud-off, `'Something went wrong'`, `'Try again'` |
| `loadingBuilder` / `emptyBuilder` / `errorBuilder` | Replace a state with your own widget. | built-in |
| `duration` | Length of the fade between states. | 250 ms |

## 🧩 BaseStateView

**What it does:** shows one of four states (**loading**, **empty**,
**error** or **content**) with a smooth fade between them.

**Use it when** you already keep track of loading and errors yourself, for
example with Bloc, Provider, Riverpod or GetX. If you don't, use
[`BaseFutureView`](#-basefutureview) instead; it does this for you.

```dart
BaseStateView(
  state: switch (_orders) {
    null => .loading,
    [] => .empty,
    _ => .content,
  },
  emptyTitle: 'No orders yet',
  emptyMessage: 'When you place an order, it will show up here.',
  errorMessage: _error,
  onRetry: _load,      // shows a "Try again" button on the error state
  onRefresh: _load,    // pull-to-refresh, also on the empty and error states
  child: OrderList(orders: _orders ?? const []),
)
```

With Bloc it looks like this:

```dart
BlocBuilder<OrdersBloc, OrdersState>(
  builder: (context, s) => BaseStateView(
    state: switch (s.status) {
      Status.loading => .loading,
      Status.failure => .error,
      Status.success when s.orders.isEmpty => .empty,
      Status.success => .content,
    },
    onRetry: () => context.read<OrdersBloc>().add(OrdersRequested()),
    child: OrderList(orders: s.orders),
  ),
)
```

**Your own empty or error design** that still matches the default look: use
`BaseStateMessage`:

```dart
BaseStateView(
  state: state,
  emptyBuilder: (_) => BaseStateMessage(
    icon: Icons.search_off,
    title: 'No results',
    message: 'Try a different word.',
    action: TextButton(onPressed: _clear, child: const Text('Clear search')),
  ),
  child: results,
)
```

| Option | What it does | Default |
| --- | --- | --- |
| `state` | **Required.** `.loading`, `.empty`, `.error` or `.content`. | — |
| `child` | **Required.** Shown in the content state. | — |
| `emptyIcon` / `emptyTitle` / `emptyMessage` | Look of the empty state. | inbox, `'Nothing here yet'`, none |
| `errorIcon` / `errorTitle` / `errorMessage` | Look of the error state. | cloud-off, `'Something went wrong'`, none |
| `onRetry` / `retryLabel` | The **Try again** button; hidden when `onRetry` is empty. | none, `'Try again'` |
| `onRefresh` | Pull-to-refresh in every state except loading. | none |
| `loadingBuilder` / `emptyBuilder` / `errorBuilder` | Replace a state completely. | built-in |
| `duration` | Length of the fade between states. | 250 ms |

## 🌐 BaseApiClient

**What it does:** talks to your server. It adds the login token to every
request, tells you when requests are running (to show a spinner), gets a new
token when the old one expires, and retries when the network hiccups. It is
built on the popular [`dio`](https://pub.dev/packages/dio) package.

### Basic use

```dart
final api = BaseApiClient(
  baseUrl: 'https://api.example.com',
  tokenProvider: () => myTokenStore.accessToken,   // where your token lives
  logger: kDebugMode ? debugPrint : null,          // print requests while debugging
);

final res = await api.get('/v1/profile');
if (res.statusCode == 200) {
  final profile = Profile.fromJson(res.data as Map<String, dynamic>);
}
```

Available methods: `get`, `post`, `put`, `patch`, `delete` and
`postFormData` (file uploads). Each one returns dio's normal `Response`.

Useful per-request switches:

* `authenticated: false`: don't send the token (login, sign-up).
* `showLoader: false`: don't trigger `onLoadingChanged` (background polling).

Error codes below 500 (like `404` or `422`) come back as a normal response,
so you can read the server's error message from `res.data`. Server crashes
(500 and up), timeouts and "no internet" throw a `DioException`; catch it
with `try/catch`.

### Automatic token refresh

Login tokens expire. Without this, your users would suddenly be logged out
or see errors. With it, the client quietly gets a new token and repeats the
request:

```dart
final api = BaseApiClient(
  baseUrl: 'https://api.example.com',
  tokenProvider: () => tokens.access,

  // Runs when the server answers 401 ("token expired").
  // Get a new token, save it, and return true. Return false if you can't.
  onTokenRefresh: () async {
    final res = await refreshClient.post(
      '/auth/refresh',
      data: {'refresh_token': tokens.refresh},
      authenticated: false,
    );
    if (res.statusCode != 200) return false;
    await tokens.save(res.data as Map<String, dynamic>);
    return true;
  },

  // Runs when the token can't be renewed: send the user to the login screen.
  onSessionExpired: () => authController.logout(),
);
```

* If five requests fail at the same time, the token is refreshed **once**,
  not five times.
* Each request is repeated **at most once**, so there is never an endless
  loop.
* Call the refresh endpoint with `authenticated: false` (or from a separate
  client) so its own `401` can't start another refresh.

### Fit the refresh to your backend

Three optional hooks, all off by default:

```dart
final api = BaseApiClient(
  baseUrl: 'https://api.example.com',
  tokenProvider: () => tokens.access,
  onTokenRefresh: refreshTokens,
  onSessionExpired: signOut,

  // A 401 from sign-in means "wrong password", not "token expired":
  // return it as it is, without refreshing or signing out.
  shouldRefresh: (request) => !request.path.startsWith('/auth/'),

  // The server says the session was revoked: refreshing can't help,
  // so sign out straight away.
  isSessionRevoked: (response) =>
      (response?.data as Map?)?['code'] == 'SESSION_REVOKED',

  // Five requests failing together call signOut once, not five times.
  expireSessionOnce: true,
);
```

With `expireSessionOnce`, `onSessionExpired` can run again after a refresh
succeeds, after an authenticated request succeeds (the user signed in
again), or after you call `api.resetSessionExpired()`.

### Automatic retries

Phones lose signal all the time. Ask the client to try again:

```dart
final api = BaseApiClient(
  baseUrl: 'https://api.example.com',
  maxRetries: 2,                                   // try up to 2 more times
  retryDelay: const Duration(milliseconds: 500),   // wait 0.5 s, then 1 s
);
```

Retries happen after timeouts, "no connection" errors and server answers
`502`, `503` and `504`. Only **GET, HEAD, PUT and DELETE** are retried.
**POST and PATCH are never retried**, because sending them twice could, for
example, place an order twice.

### Show a spinner while requests run

```dart
final api = BaseApiClient(
  baseUrl: 'https://api.example.com',
  onLoadingChanged: (busy) => loading.value = busy,
);
```

It turns `true` when the first request starts and `false` only after the
**last** one finishes, so overlapping requests don't hide the spinner too
early.

### All BaseApiClient options

| Option | What it does | Default |
| --- | --- | --- |
| `baseUrl` | **Required.** Start of every URL. | — |
| `tokenProvider` | Returns the current token (can be `async`). | none |
| `onTokenRefresh` | Gets a new token after a `401`; return `true` on success. | none |
| `onSessionExpired` | Runs when the token can't be renewed. | none |
| `maxRetries` / `retryDelay` | Retries for network problems. | `0` / 500 ms |
| `onLoadingChanged` | `true` while any request is running. | none |
| `logger` | Prints each request and response. **Debug builds only.** | none |
| `timeout` | Connect, send and receive timeout. | 45 s |
| `contentType` | Default content type. | JSON |
| `validateStatus` | Which status codes count as success. | below 500 |
| `interceptors` | Extra dio interceptors. | none |
| `shouldRefresh` | Which `401`s go through refresh and `onSessionExpired`. | all |
| `isSessionRevoked` | Recognises a revoked session: no refresh, sign out. | none |
| `expireSessionOnce` | Call `onSessionExpired` once for requests that fail together. | `false` |

Per request, `post`, `put` and `patch` take a `timeout` (send and receive),
and `postFormData` takes `timeout` (send) and `receiveTimeout`.

Anything else dio can do (cancelling, downloads…) is on `api.dio`.

> **Privacy:** pass `logger` only in debug builds. Responses often contain
> personal data, and on Android other apps can read printed logs.

## 💾 BasePrefs

**What it does:** saves small values on the phone that survive an app
restart, like "dark mode on" or "onboarding already seen". It wraps
[`shared_preferences`](https://pub.dev/packages/shared_preferences) so you
can read values without `await`.

**Step 1:** load it once when the app starts:

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await BasePrefs.init();
  runApp(const MyApp());
}
```

**Step 2:** read and write anywhere:

```dart
// Write
await BasePrefs.setBool('seen_onboarding', true);
await BasePrefs.setString('language', 'en');

// Read: always returns a value, never null
final seen = BasePrefs.getBool('seen_onboarding');            // false if never saved
final lang = BasePrefs.getString('language', defaultValue: 'en');

// Save a whole group of settings at once
await BasePrefs.setJson('settings', {'theme': 'dark', 'fontSize': 14});
final settings = BasePrefs.getJson('settings') ?? {};          // null if missing or broken
```

Also available: `getInt`/`setInt`, `getDouble`/`setDouble`,
`getStringList`/`setStringList`, `containsKey`, `remove` and `clear`.

Need to know whether a value was ever saved? `getStringOrNull` returns
`null` for a missing key instead of `''`. `removeByPrefix('draft_')` removes
a whole group of keys, and `keys` lists everything stored.

> **Never store passwords or login tokens here.** It is a plain text file on
> the phone. Use
> [`flutter_secure_storage`](https://pub.dev/packages/flutter_secure_storage)
> for secrets.

## 🔤 BaseTextStyles

**What it does:** set your font **once**, then use it in any of 9 weights
(thin to black) anywhere in the app.

```dart
void main() {
  BaseTextStyles.instance = BaseTextStyles(
    fontFamily: 'Poppins',        // the font name from your pubspec.yaml
    fontSize: 14,
    color: '151D31'.toColor(),
  );
  runApp(const MyApp());
}

// Anywhere:
Text('Heading', style: BaseTextStyles.instance.semiBold)
Text('Body',    style: BaseTextStyles.instance.regular)
Text('Big red', style: BaseTextStyles.instance.bold.copyWith(fontSize: 24, color: Colors.red))
```

| Getter | Weight | | Getter | Weight |
| --- | --- | - | --- | --- |
| `thin` | 100 | | `medium` | 500 |
| `extraLight` | 200 | | `semiBold` | 600 |
| `light` | 300 | | `bold` | 700 |
| `regular` | 400 | | `extraBold` | 800 |
| | | | `black` | 900 |

Need a second font for headings? Make another one:
`final headings = BaseTextStyles(fontFamily: 'PlayfairDisplay');`

**Remember to add the font files to your own `pubspec.yaml`.** This package
gives you the styles, not the fonts:

```yaml
flutter:
  fonts:
    - family: Poppins
      fonts:
        - asset: assets/fonts/Poppins-Regular.ttf
        - asset: assets/fonts/Poppins-Bold.ttf
          weight: 700
```

## 🎨 Hex colours

**What it does:** lets you write colours the way designers send them, as
`'#1364FF'`, and turn colours back into text.

```dart
class AppColors {
  static final Color primary = '#1364FF'.toColor();
  static final Color surface = 'F8FAFF'.toColor();   // '#' is optional
  static final Color danger  = 'F00'.toColor();      // short form
  static final Color overlay = '801364FF'.toColor(); // 50% see-through
}

AppColors.primary.toHex();   // '#1364FF'
```

* Accepts 3, 4, 6 or 8 digits. With 8 digits the **first two are
  transparency** (`AARRGGBB`), like Flutter's own `Color(0xAARRGGBB)`, not
  the CSS order.
* For colours from a server or user input, use `tryToColor()`. It returns
  `null` instead of crashing on a bad value:

```dart
final accent = (json['accent'] as String?)?.tryToColor() ?? AppColors.primary;
```

## 🖼 SvgImageWidget

**What it does:** shows an SVG icon from your assets in any colour.

```dart
SvgImageWidget(
  asset: 'assets/icons/search.svg',
  height: 24,
  color: AppColors.primary,      // leave empty to keep the SVG's own colours
  semanticsLabel: 'Search',      // read aloud by screen readers
)
```

| Option | Default |
| --- | --- |
| `asset` | **required** |
| `height` / `width` | SVG's own size |
| `size` | sets `width` and `height` together |
| `color` | SVG's own colours |
| `fit` | `BoxFit.contain` |
| `alignment` | `Alignment.center` |
| `semanticsLabel` | none (skipped by screen readers) |

## 📍 BaseLocationService

**What it does:** gets the phone's location. It asks for permission when
needed, and when it fails it tells you **why**, so you can show the right
message.

```dart
final result = await BaseLocationService.getCurrentPosition();

switch (result.failure) {
  case null: // success
    print('${result.position!.latitude}, ${result.position!.longitude}');
  case .serviceDisabled: // location is switched off on the phone
    await BaseLocationService.openLocationSettings();
  case .denied: // the user said "no" this time
    showMessage('We need your location to find shops near you.');
  case .deniedForever: // the user said "never ask again"
    await BaseLocationService.openAppSettings();
}
```

`getLastKnownPosition()` returns the last saved location instantly, handy
while the real one loads.

**Setup:** add the permission texts to your app: `NSLocationWhenInUseUsageDescription`
in `ios/Runner/Info.plist` and `ACCESS_FINE_LOCATION` in
`android/app/src/main/AndroidManifest.xml`. See the
[`geolocator` setup guide](https://pub.dev/packages/geolocator).

## 🔔 BaseNotificationService

**What it does:** shows notifications on the phone. It has **its own
import** (so the rest of the package also runs on the web):

```dart
import 'package:base_widget_flutter/notifications.dart';
```

```dart
// Once, when the app starts:
await BaseNotificationService.init(
  androidIcon: '@mipmap/ic_launcher',
  channelId: 'reminders',               // pick once, never change it
  channelName: 'Appointment reminders', // shown in the phone's settings
  requestPermissions: false,            // ask later, at a better moment
  onTap: (response) => openPage(response.payload),
);

// When it makes sense to the user:
await BaseNotificationService.requestPermissions();

// Show one:
await BaseNotificationService.show(
  title: 'Appointment tomorrow',
  body: '10:30 with Dr. Patel',
  payload: '/appointments/42',          // handed to onTap
);
```

Also: `cancel(id)`, `cancelAll()`, and `openSettings()` to send users to the
phone's notification settings if they turned notifications off. For
scheduling and more, use `BaseNotificationService.plugin`.

**Setup:** do the [Android setup](#android-setup) first, then see the
[`flutter_local_notifications` setup guide](https://pub.dev/packages/flutter_local_notifications)
for the Android icon, `POST_NOTIFICATIONS` permission and iOS steps.

## 🎛 BaseConfig

**What it does:** sets the look of this package's widgets **once**, at the
root of your app, so they match your design without passing the same options
on every screen.

```dart
MaterialApp(
  builder: (context, child) => BaseConfig(
    loadingIndicator: const MySpinner(),
    stateTitleStyle: MyTextStyles.title,
    stateMessageStyle: MyTextStyles.body,
    stateIconColor: MyColors.primary,
    stateErrorIconColor: MyColors.error,
    retryButtonBuilder: (context, onRetry, label) =>
        MyButton(text: label, onPressed: onRetry),
    child: child!,
  ),
)
```

* Every option is optional. Anything you leave out keeps the built-in look.
* A value passed to a widget directly (`loadingIndicator:`,
  `loadingBuilder:`…) always wins.
* Without a `BaseConfig`, everything looks exactly as in 3.0.

## 📐 Responsive layout

**What it does:** keeps your phone layout as it is, and stops content
stretching edge to edge on tablets and foldables.

```dart
// Lists and details: capped at 720 and centred
BaseResponsiveCenter(child: ListView(children: items))

// Forms: full width on a phone; capped at 480 and centred on a tablet
BaseResponsiveScrollView(child: Form(child: fields))
```

Both keep content out of side insets such as a notch in landscape. Change the
widths for the whole app with
`BaseConfig(breakpoints: BaseBreakpoints(contentMaxWidth: 640))`, or for one
widget with `maxWidth:`.

## 🧾 SafeJson and BaseApiResponse

**`SafeJson`** reads JSON values without crashing. `json['id'] as int`
throws when the server sends `"12"` or `null`; `SafeJson.asInt` returns `12`
or `null`:

```dart
factory User.fromJson(Map<String, dynamic> json) => User(
  id: SafeJson.asInt(json['id']),
  name: SafeJson.asString(json['name']),
  isAdmin: SafeJson.asBool(json['is_admin']) ?? false,
);
```

Also `asNum`, `asDouble`, `asMap` and `asList`. They live on one class, so
they never clash with helpers your app already has.

**`BaseApiResponse`** reads the common envelope from a `BaseApiClient`
response:

```dart
final res = BaseApiResponse.fromResponse(await api.get('/v1/orders'));
if (res.isSuccess) {
  final orders = SafeJson.asList(res.data);
} else {
  showMessage(res.message ?? 'Something went wrong');
}
```

* `code` comes from the body's `code`, else `success` (`true` → 200,
  anything else → 400), else the HTTP status.
* `data` is the body's `data` when the body has a `data`, `success` or
  `code` key, otherwise the whole body.
* `isSuccess` is any 2xx code.

## ✅ BaseValidators

**What it does:** ready-made `TextFormField` validators. Every message can
be replaced.

```dart
TextFormField(validator: BaseValidators.required(message: 'Name is required'))
TextFormField(validator: BaseValidators.email())
TextFormField(
  validator: BaseValidators.digits(
    length: 10,
    requiredMessage: 'Please enter your phone number',
    invalidMessage: 'Please enter a valid 10-digit phone number',
  ),
)
```

Values are trimmed first. Pass `isRequired: false` to let an empty value
through.

## 🧪 Putting it together: a real screen

A complete orders screen with login token, auto-refreshing token, retries,
loading / empty / error states and pull-to-refresh, in about 40 lines:

```dart
import 'package:base_widget_flutter/base_widget_flutter.dart';
import 'package:material_ui/material_ui.dart';

// One client for the whole app.
final api = BaseApiClient(
  baseUrl: 'https://api.example.com',
  tokenProvider: () => tokens.access,
  onTokenRefresh: tokens.refresh,          // returns true when renewed
  onSessionExpired: () => navigatorKey.currentState
      ?.pushNamedAndRemoveUntil('/login', (_) => false),
  maxRetries: 2,
);

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  Future<List<Order>> _loadOrders() async {
    final res = await api.get('/v1/orders');
    final list = res.data as List<dynamic>;
    return list.map((json) => Order.fromJson(json)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return BaseWidget(
      bodyAppBar: AppBar(title: const Text('My orders')),
      body: BaseFutureView<List<Order>>(
        load: _loadOrders,
        emptyTitle: 'No orders yet',
        emptyMessage: 'When you place an order, it will show up here.',
        errorMessage: (_) => 'Could not load your orders. Check your internet.',
        builder: (context, orders) => ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: orders.length,
          itemBuilder: (context, i) => ListTile(title: Text(orders[i].title)),
        ),
      ),
    );
  }
}
```

A full runnable demo app lives in [`example/`](example/lib/main.dart).

## 🚚 Upgrading from 2.x

**1. Check your Flutter version.** 3.0 needs Flutter **3.47 or newer**:

```bash
flutter --version     # if older:  flutter upgrade
```

**2. Update the package** in `pubspec.yaml`, then run `flutter pub get`:

```yaml
dependencies:
  base_widget_flutter: ^3.0.0
```

**3. Using notifications?** Add the new import in the files that use
`BaseNotificationService`:

```dart
import 'package:base_widget_flutter/notifications.dart';
```

**4. Android build says "requires core library desugaring"?** That is the
same one-time setup 2.x needed; see
[Android setup](#android-setup).

**5. Optional: move your app to `material_ui`.** Your app keeps working with
`package:flutter/material.dart`; this package adapts by itself. When you're
ready, run:

```bash
dart fix --apply --code=migrate_design_widgets
```

Nothing else changed: every 2.x screen keeps working as before. See the
[CHANGELOG](CHANGELOG.md) for the full list.

<details>
<summary><b>Upgrading from 1.x</b></summary>

Two behaviours changed in 2.0, both because they were bugs:

* The background was hardcoded to white, which broke dark mode. To keep it,
  pass `backgroundColor: Colors.white`.
* `canPop` was ignored, so back navigation always worked. It now works and
  defaults to `true`. Pass `canPop: false` where you want back blocked.

</details>

## 🛠 Troubleshooting

<details>
<summary><b><code>StateError: BasePrefs used before init()</code></b></summary>

Add `await BasePrefs.init();` in `main()`, after
`WidgetsFlutterBinding.ensureInitialized();` and before `runApp(...)`. See
[BasePrefs](#-baseprefs).
</details>

<details>
<summary><b>Pull-to-refresh doesn't work</b></summary>

The content must be scrollable even when it is short. Add
`physics: const AlwaysScrollableScrollPhysics()` to your `ListView`,
`GridView` or `CustomScrollView`.
</details>

<details>
<summary><b>My font doesn't show up</b></summary>

`BaseTextStyles` only picks the font name. The font files must be listed
under `flutter: fonts:` in **your app's** `pubspec.yaml`, and `fontFamily`
must match `family:` exactly. Restart the app (hot reload doesn't load new
fonts).
</details>

<details>
<summary><b>My SVG doesn't show up</b></summary>

List the file or folder under `flutter: assets:` in your `pubspec.yaml`, for
example `- assets/icons/`, and check the path in `asset:` is spelled the
same.
</details>

<details>
<summary><b><code>FormatException: Not a valid hex colour</code></b></summary>

The text isn't a colour, e.g. a typo or an empty value from the server. Use
`tryToColor()` with a fallback:
`value.tryToColor() ?? Colors.blue`.
</details>

<details>
<summary><b>Users get logged out after some time</b></summary>

Their token expired. Add `onTokenRefresh` to `BaseApiClient`; see
[Automatic token refresh](#automatic-token-refresh).
</details>

<details>
<summary><b>Location is always <code>denied</code></b></summary>

Add the permission texts to `Info.plist` (iOS) and `AndroidManifest.xml`
(Android). Without them the system refuses silently. See
[BaseLocationService](#-baselocationservice).
</details>

<details>
<summary><b>Android build fails: "requires core library desugaring to be enabled"</b></summary>

Do the one-time [Android setup](#android-setup): two small additions to
`android/app/build.gradle.kts`.
</details>

<details>
<summary><b><code>BaseNotificationService</code> isn't found after upgrading</b></summary>

It moved to its own import in 3.0:
`import 'package:base_widget_flutter/notifications.dart';`
</details>

## ❓ FAQ

<details>
<summary><b>Do I have to use every part of the package?</b></summary>

No. Each piece works alone. Use only `BaseWidget`, only `BaseApiClient`, or
any mix.
</details>

<details>
<summary><b>Does it work with Provider, Riverpod, Bloc, GetX…?</b></summary>

Yes. Everything takes plain values like `isLoading` and `state`, so set them
from whatever you already use. See the Bloc example under
[BaseStateView](#-basestateview).
</details>

<details>
<summary><b>BaseFutureView or BaseStateView?</b></summary>

`BaseFutureView` if you just want to load something and show it. It does
everything for you. `BaseStateView` if your loading and error state already
lives somewhere else (Bloc, Riverpod…).
</details>

<details>
<summary><b>Which platforms are supported?</b></summary>

Android, iOS, web (including WebAssembly), Windows, macOS and Linux.
Location and notifications need the setup described by
[`geolocator`](https://pub.dev/packages/geolocator) and
[`flutter_local_notifications`](https://pub.dev/packages/flutter_local_notifications).
</details>

<details>
<summary><b>Does it support dark mode?</b></summary>

Yes. No colours are hardcoded; everything follows your app's `Theme`.
</details>

## 📖 Words used in this guide

| Word | Meaning |
| --- | --- |
| **Widget** | A piece of the screen in Flutter: a button, a text, a whole page. |
| **Scaffold** | Flutter's basic page layout: top bar, body, bottom bar. `BaseWidget` is built on it. |
| **Future / async / await** | Work that finishes later, like downloading data. `await` waits for it. |
| **State** | What the screen currently shows: loading, empty, error or content. |
| **API** | The address on your server that the app asks for data. |
| **Token** | A temporary "pass" proving the user is logged in. It expires after a while. |
| **401** | The server's answer meaning "your token is missing or expired". |
| **Pull-to-refresh** | Dragging a list down to load it again. |
| **Hex colour** | A colour written as text, like `#1364FF`. |

## ⭐ Support the project

If base_widget_flutter saves you time, please **give it a 👍 on
[pub.dev](https://pub.dev/packages/base_widget_flutter)** and a **⭐ on
[GitHub](https://github.com/rutvikpipariya/base_widget_flutter)**. It helps
other developers find it.

Found a bug or want a feature?
[Open an issue](https://github.com/rutvikpipariya/base_widget_flutter/issues).
Every report is read.

## 🤝 Contributing

Issues and pull requests are welcome. See [CONTRIBUTING](CONTRIBUTING.md).

## 📄 License

[MIT](LICENSE)
