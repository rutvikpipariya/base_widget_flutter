/// [BaseStateView]: one widget for the loading, empty, error and content
/// states every data-driven screen has.
library;

import 'package:base_widget_flutter/base/base_config.dart';
import 'package:base_widget_flutter/src/material_bridge.dart';
import 'package:material_ui/material_ui.dart';

/// The state a [BaseStateView] is showing.
enum BaseViewState {
  /// Data is being fetched; shows a progress indicator.
  loading,

  /// The fetch succeeded but returned nothing; shows the empty message.
  empty,

  /// The fetch failed; shows the error message and a retry button.
  error,

  /// Data is available; shows the child.
  content,
}

/// Switches between loading, empty, error and content with a cross-fade.
///
/// Every list or detail screen needs the same four states. Instead of
/// rebuilding the spinner, the "nothing here yet" placeholder and the retry
/// button on each screen, drive one widget with a [BaseViewState]:
///
/// ```dart
/// BaseStateView(
///   state: _orders == null
///       ? BaseViewState.loading
///       : _orders!.isEmpty
///           ? BaseViewState.empty
///           : BaseViewState.content,
///   emptyTitle: 'No orders yet',
///   emptyMessage: 'Your orders will show up here.',
///   onRetry: _load,
///   child: OrderList(orders: _orders ?? const []),
/// )
/// ```
///
/// Colours and text come from the ambient [Theme], so dark mode works. Pass
/// [loadingBuilder], [emptyBuilder] or [errorBuilder] to replace a state
/// entirely, e.g. with your own illustration or a [BaseStateMessage].
///
/// Pass [onRefresh] for pull-to-refresh. It works in the empty and error
/// states too, so a user can pull an empty list to check again.
///
/// To have the states driven for you by a future, use [BaseFutureView].
class BaseStateView extends StatelessWidget {
  /// Creates a view that shows [child] in the [BaseViewState.content] state.
  const BaseStateView({
    super.key,
    required this.state,
    required this.child,
    this.emptyIcon = Icons.inbox_outlined,
    this.emptyTitle = 'Nothing here yet',
    this.emptyMessage,
    this.errorIcon = Icons.cloud_off_outlined,
    this.errorTitle = 'Something went wrong',
    this.errorMessage,
    this.onRetry,
    this.retryLabel = 'Try again',
    this.loadingBuilder,
    this.emptyBuilder,
    this.errorBuilder,
    this.onRefresh,
    this.duration = const Duration(milliseconds: 250),
  });

  /// Which state to show.
  final BaseViewState state;

  /// Shown in the [BaseViewState.content] state.
  final Widget child;

  /// Icon of the empty state.
  final IconData emptyIcon;

  /// Headline of the empty state.
  final String emptyTitle;

  /// Optional explanation under [emptyTitle].
  final String? emptyMessage;

  /// Icon of the error state.
  final IconData errorIcon;

  /// Headline of the error state.
  final String errorTitle;

  /// Optional explanation under [errorTitle], e.g. the failure reason.
  final String? errorMessage;

  /// Called by the retry button of the error state. The button is hidden
  /// when this is null.
  final VoidCallback? onRetry;

  /// Label of the retry button.
  final String retryLabel;

  /// Replaces the default loading indicator.
  final WidgetBuilder? loadingBuilder;

  /// Replaces the default empty state.
  final WidgetBuilder? emptyBuilder;

  /// Replaces the default error state.
  final WidgetBuilder? errorBuilder;

  /// Enables pull-to-refresh in the content, empty and error states.
  ///
  /// The returned future keeps the refresh indicator visible until it
  /// completes. In the content state [child] must be scrollable; use
  /// `AlwaysScrollableScrollPhysics` so short lists can still be pulled. The
  /// empty and error states are made pullable for you.
  final RefreshCallback? onRefresh;

  /// Length of the cross-fade between states.
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return MaterialBridge(
      child: Builder(
        builder: (context) {
          final view = AnimatedSwitcher(
            duration: duration,
            child: KeyedSubtree(
              key: ValueKey(state),
              child: _buildState(context),
            ),
          );
          final refresh = onRefresh;
          if (refresh == null || state == .loading) {
            return view;
          }
          return RefreshIndicator(onRefresh: refresh, child: view);
        },
      ),
    );
  }

  Widget _pullable(Widget child) =>
      onRefresh == null ? child : _Pullable(child: child);

  Widget _buildState(BuildContext context) {
    switch (state) {
      case .loading:
        return loadingBuilder?.call(context) ??
            Center(
              child:
                  BaseConfig.maybeOf(context)?.loadingIndicator ??
                  const CircularProgressIndicator(),
            );
      case .empty:
        return _pullable(
          emptyBuilder?.call(context) ??
              BaseStateMessage(
                icon: emptyIcon,
                title: emptyTitle,
                message: emptyMessage,
              ),
        );
      case .error:
        return _pullable(
          errorBuilder?.call(context) ??
              BaseStateMessage(
                icon: errorIcon,
                title: errorTitle,
                message: errorMessage,
                isError: true,
                action: switch (onRetry) {
                  null => null,
                  final retry =>
                    BaseConfig.maybeOf(context)?.retryButtonBuilder
                            ?.call(context, retry, retryLabel) ??
                        FilledButton.tonalIcon(
                          onPressed: retry,
                          icon: const Icon(Icons.refresh),
                          label: Text(retryLabel),
                        ),
                },
              ),
        );
      case .content:
        return child;
    }
  }
}

/// Makes a non-scrollable state fill the viewport and respond to a pull.
class _Pullable extends StatelessWidget {
  const _Pullable({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: child,
        ),
      ),
    );
  }
}

/// The centred icon, title, message and action that [BaseStateView] shows
/// for its empty and error states.
///
/// Use it to build a custom state that still matches the defaults:
///
/// ```dart
/// BaseStateView(
///   state: state,
///   emptyBuilder: (_) => BaseStateMessage(
///     icon: Icons.search_off,
///     title: 'No results',
///     message: 'Try a different search term.',
///     action: TextButton(onPressed: clear, child: const Text('Clear')),
///   ),
///   child: results,
/// )
/// ```
class BaseStateMessage extends StatelessWidget {
  /// Creates a state message.
  const BaseStateMessage({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.isError = false,
    this.action,
  });

  /// Icon shown in a tinted circle above [title].
  final IconData icon;

  /// Headline.
  final String title;

  /// Optional explanation under [title].
  final String? message;

  /// Tints the icon with the theme's error colour instead of its primary.
  final bool isError;

  /// Optional widget under the text, usually a button.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final config = BaseConfig.maybeOf(context);
    final accent = isError
        ? config?.stateErrorIconColor ?? scheme.error
        : config?.stateIconColor ?? scheme.primary;

    return Center(
      child: Padding(
        padding: const .all(32),
        child: Column(
          mainAxisSize: .min,
          children: [
            Container(
              padding: const .all(20),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.12),
                shape: .circle,
              ),
              child: Icon(icon, size: 40, color: accent),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: config?.stateTitleStyle ?? theme.textTheme.titleMedium,
              textAlign: .center,
            ),
            if (message != null) ...[
              const SizedBox(height: 8),
              Text(
                message!,
                style:
                    config?.stateMessageStyle ??
                    theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                textAlign: .center,
              ),
            ],
            if (action != null) ...[const SizedBox(height: 24), action!],
          ],
        ),
      ),
    );
  }
}
