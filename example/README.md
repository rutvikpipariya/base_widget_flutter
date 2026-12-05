# base_widget_flutter example

A four-tab showcase of the package. Every screen is in
[`lib/main.dart`](lib/main.dart), with comments in plain English.

| Tab | What it shows |
| --- | --- |
| **Overlay** | `BaseWidget` with a blurred loading overlay (`isLoading`, `loadingMessage`, `loadingBlur`), a "Discard changes?" prompt (`canPop` + `onPopBlocked`) and `dismissKeyboardOnTap`. |
| **Auto load** | `BaseFutureView` loading a fake order list: a spinner, an empty result (search "xyz"), a random error with a retry button, and pull-to-refresh. |
| **States** | `BaseStateView` switched by hand between loading, empty, error and content, with pull-to-refresh. |
| **Styles** | `BaseTextStyles` font weights, and hex colours with `toColor()` and `toHex()`. |

## Run it

```sh
cd example
flutter create . --platforms=android,ios   # first time only
flutter run
```
