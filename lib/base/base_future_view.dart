/// [BaseFutureView]: loads data and shows the loading, empty, error and
/// content states for you.
library;

import 'dart:async';

import 'package:base_widget_flutter/base/base_state_view.dart';
import 'package:material_ui/material_ui.dart';

/// Builds the content of a [BaseFutureView] from the loaded data.
typedef BaseDataWidgetBuilder<T> = Widget Function(
  BuildContext context,
  T data,
);

/// Runs [load] and shows its loading, empty, error and content states.
///
/// [BaseStateView] needs you to track the state yourself. This does it for
/// you, including retry, pull-to-refresh and ignoring results that arrive
/// after a newer load has started:
///
/// ```dart
/// BaseFutureView<List<Order>>(
///   load: () => repository.fetchOrders(),
///   emptyTitle: 'No orders yet',
///   builder: (context, orders) => ListView.builder(
///     physics: const AlwaysScrollableScrollPhysics(),
///     itemCount: orders.length,
///     itemBuilder: (_, i) => OrderTile(orders[i]),
///   ),
/// )
/// ```
///
/// Data counts as empty when it is null, an empty [Iterable], an empty [Map]
/// or an empty [String]; pass [isEmpty] to decide yourself. The error state
/// shows [errorMessage]'s text for the thrown error, and its retry button
/// runs [load] again.
///
/// To reload from outside, e.g. after saving a new item, give the view a
/// `GlobalKey<BaseFutureViewState<T>>` and call
/// [BaseFutureViewState.reload], or change [loadKey].
class BaseFutureView<T> extends StatefulWidget {
  /// Creates a view that runs [load] as soon as it is first built.
  const BaseFutureView({
    super.key,
    required this.load,
    required this.builder,
    this.loadKey,
    this.isEmpty,
    this.errorMessage,
    this.refreshable = true,
    this.keepDataOnRefreshError = true,
    this.onError,
    this.emptyIcon = Icons.inbox_outlined,
    this.emptyTitle = 'Nothing here yet',
    this.emptyMessage,
    this.errorIcon = Icons.cloud_off_outlined,
    this.errorTitle = 'Something went wrong',
    this.retryLabel = 'Try again',
    this.loadingBuilder,
    this.emptyBuilder,
    this.errorBuilder,
    this.duration = const Duration(milliseconds: 250),
  });

  /// Fetches the data. Called on first build, on retry, on pull-to-refresh
  /// and whenever [loadKey] changes.
  final Future<T> Function() load;

  /// Builds the content state from the loaded data.
  final BaseDataWidgetBuilder<T> builder;

  /// Runs [load] again whenever this value changes, e.g. a search query or a
  /// selected filter.
  final Object? loadKey;

  /// Decides whether loaded data shows the empty state.
  final bool Function(T data)? isEmpty;

  /// Turns a thrown error into the text shown under [errorTitle].
  ///
  /// Null shows no explanation. Avoid showing raw exception text to users.
  final String? Function(Object error)? errorMessage;

  /// Enables pull-to-refresh in the content, empty and error states.
  final bool refreshable;

  /// Whether a failed pull-to-refresh keeps showing the earlier data instead
  /// of switching to the error state. [onError] is still called.
  final bool keepDataOnRefreshError;

  /// Called with every error [load] throws, e.g. to log it or show a
  /// snack bar.
  final void Function(Object error, StackTrace stackTrace)? onError;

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

  /// Label of the retry button.
  final String retryLabel;

  /// Replaces the default loading indicator.
  final WidgetBuilder? loadingBuilder;

  /// Replaces the default empty state.
  final WidgetBuilder? emptyBuilder;

  /// Replaces the default error state; receives the thrown error.
  final Widget Function(BuildContext context, Object error)? errorBuilder;

  /// Length of the cross-fade between states.
  final Duration duration;

  @override
  State<BaseFutureView<T>> createState() => BaseFutureViewState<T>();
}

/// State of a [BaseFutureView], reachable through a [GlobalKey] to call
/// [reload].
class BaseFutureViewState<T> extends State<BaseFutureView<T>> {
  BaseViewState _state = .loading;
  T? _data;
  bool _hasData = false;
  Object? _error;
  int _generation = 0;

  /// The data from the last successful load, or null.
  T? get data => _data;

  /// The error from the last failed load, or null.
  Object? get error => _error;

  @override
  void initState() {
    super.initState();
    _run(showLoading: true);
  }

  @override
  void didUpdateWidget(covariant BaseFutureView<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.loadKey != widget.loadKey) {
      _run(showLoading: true);
    }
  }

  /// Runs [BaseFutureView.load] again.
  ///
  /// With [showLoading] the loading state replaces the current content;
  /// without it the content stays until the new data arrives, as it does for
  /// pull-to-refresh. Completes when the load finishes, successfully or not.
  Future<void> reload({bool showLoading = false}) =>
      _run(showLoading: showLoading);

  Future<void> _run({required bool showLoading}) async {
    final generation = ++_generation;
    if (showLoading && _state != .loading) {
      setState(() => _state = .loading);
    } else if (showLoading) {
      _state = .loading;
    }

    try {
      final data = await widget.load();
      if (!mounted || generation != _generation) {
        return;
      }
      setState(() {
        _data = data;
        _hasData = true;
        _error = null;
        _state = _isEmpty(data) ? .empty : .content;
      });
    } catch (error, stackTrace) {
      if (!mounted || generation != _generation) {
        return;
      }
      widget.onError?.call(error, stackTrace);
      if (!showLoading &&
          widget.keepDataOnRefreshError &&
          _hasData &&
          _state != .error) {
        return;
      }
      setState(() {
        _error = error;
        _state = .error;
      });
    }
  }

  bool _isEmpty(T data) {
    final check = widget.isEmpty;
    if (check != null) {
      return check(data);
    }
    return switch (data) {
      null => true,
      Iterable<Object?>(isEmpty: true) => true,
      Map<Object?, Object?>(isEmpty: true) => true,
      String(isEmpty: true) => true,
      _ => false,
    };
  }

  @override
  Widget build(BuildContext context) {
    final error = _error;
    final errorBuilder = widget.errorBuilder;
    return BaseStateView(
      state: _state,
      duration: widget.duration,
      emptyIcon: widget.emptyIcon,
      emptyTitle: widget.emptyTitle,
      emptyMessage: widget.emptyMessage,
      errorIcon: widget.errorIcon,
      errorTitle: widget.errorTitle,
      errorMessage: error == null ? null : widget.errorMessage?.call(error),
      retryLabel: widget.retryLabel,
      onRetry: () => _run(showLoading: true),
      onRefresh: widget.refreshable ? reload : null,
      loadingBuilder: widget.loadingBuilder,
      emptyBuilder: widget.emptyBuilder,
      errorBuilder: errorBuilder == null || error == null
          ? null
          : (context) => errorBuilder(context, error),
      child: _hasData && _state == .content
          ? widget.builder(context, _data as T)
          : const SizedBox.shrink(),
    );
  }
}
