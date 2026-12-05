/// [BaseApiClient]: a configured `Dio` with bearer auth, token refresh,
/// retries, a loading signal and logging.
library;

import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show VoidCallback;

/// Supplies the bearer token for each request, or null when signed out.
typedef TokenProvider = FutureOr<String?> Function();

/// Receives one line of request/response logging.
typedef ApiLogger = void Function(String message);

/// Gets a new access token after a `401`. Return true when the token from
/// [TokenProvider] is now fresh, false when the session cannot be renewed.
typedef TokenRefresher = FutureOr<bool> Function();

/// Called with true when the first request starts and false when the last
/// one finishes.
typedef LoadingCallback = void Function(bool isLoading);

/// A configured [Dio] client with bearer auth, token refresh, retries, a
/// loading signal and logging.
///
/// ```dart
/// final api = BaseApiClient(
///   baseUrl: 'https://api.example.com',
///   tokenProvider: () => BasePrefs.getString('access_token'),
///   onLoadingChanged: (busy) => busy ? showLoader() : hideLoader(),
///   logger: debugPrint,
/// );
///
/// final res = await api.get('/v1/profile');
/// final profile = Profile.fromJson(res.data as Map<String, dynamic>);
/// ```
///
/// Every method returns Dio's own [Response], so parse it with whatever model
/// layer you already have. Pass `showLoader: false` on a request that should
/// stay silent, such as background polling.
///
/// ## Token refresh
///
/// Give [onTokenRefresh] and an authenticated request that gets a `401` is
/// sent again once with the new token. Requests that fail together share a
/// single refresh. When the refresh fails, or the retry is rejected too,
/// [onSessionExpired] runs so you can sign the user out:
///
/// ```dart
/// final api = BaseApiClient(
///   baseUrl: 'https://api.example.com',
///   tokenProvider: () => tokens.access,
///   onTokenRefresh: () async {
///     final res = await refreshApi.post(
///       '/auth/refresh',
///       data: {'refresh_token': tokens.refresh},
///       authenticated: false,
///     );
///     if (res.statusCode != 200) return false;
///     await tokens.save(res.data as Map<String, dynamic>);
///     return true;
///   },
///   onSessionExpired: () => authBloc.add(SignedOut()),
/// );
/// ```
///
/// Call the refresh endpoint from a separate client, or with
/// `authenticated: false`, so its own `401` cannot trigger another refresh.
///
/// ## Retries
///
/// Set [maxRetries] to resend GET, HEAD, PUT and DELETE requests that fail
/// with a timeout, a connection error or a `502`/`503`/`504`. Each retry
/// waits [retryDelay] times the attempt number. POST and PATCH are never
/// retried, because repeating them can create duplicates.
class BaseApiClient {
  /// Creates a client pointed at [baseUrl].
  ///
  /// [validateStatus] decides which status codes resolve rather than throw.
  /// The default resolves everything below 500, so 4xx bodies reach your
  /// error handling instead of surfacing as a [DioException].
  BaseApiClient({
    required String baseUrl,
    this.tokenProvider,
    this.onLoadingChanged,
    this.logger,
    this.onTokenRefresh,
    this.onSessionExpired,
    this.maxRetries = 0,
    this.retryDelay = const Duration(milliseconds: 500),
    Duration timeout = const Duration(seconds: 45),
    String contentType = Headers.jsonContentType,
    bool Function(int? status)? validateStatus,
    List<Interceptor> interceptors = const <Interceptor>[],
  }) : dio = Dio(
         BaseOptions(
           baseUrl: baseUrl,
           connectTimeout: timeout,
           receiveTimeout: timeout,
           sendTimeout: timeout,
           contentType: contentType,
           validateStatus:
               validateStatus ?? (status) => status != null && status < 500,
         ),
       ) {
    dio.interceptors.add(_LifecycleInterceptor(this));
    dio.interceptors.addAll(interceptors);
  }

  /// The underlying client, for anything this wrapper does not expose —
  /// cancel tokens, extra interceptors, download.
  final Dio dio;

  /// Supplies the bearer token attached to each request.
  final TokenProvider? tokenProvider;

  /// Notified when the in-flight request count rises above or returns to zero.
  final LoadingCallback? onLoadingChanged;

  /// Receives request and response logging. Null disables it.
  ///
  /// Pass `debugPrint` in debug builds only — response bodies routinely
  /// contain personal data, and on Android `print` output is readable by
  /// other apps through logcat.
  final ApiLogger? logger;

  /// Renews the access token after a `401`. Null disables refresh.
  final TokenRefresher? onTokenRefresh;

  /// Called when an authenticated request is rejected with `401` and the
  /// token could not be refreshed. Usually signs the user out.
  final VoidCallback? onSessionExpired;

  /// How many times an idempotent request is resent after a transient
  /// failure. `0` (the default) disables retries.
  final int maxRetries;

  /// Delay before the first retry; later retries wait proportionally longer.
  final Duration retryDelay;

  int _inFlight = 0;
  Future<bool>? _refreshing;

  /// Sends a GET request.
  Future<Response<dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    bool authenticated = true,
    bool showLoader = true,
    CancelToken? cancelToken,
    void Function(int received, int total)? onReceiveProgress,
  }) => _send(
    'GET',
    headers,
    authenticated,
    showLoader,
    (options, _) => dio.get<dynamic>(
      path,
      queryParameters: queryParameters,
      cancelToken: cancelToken,
      onReceiveProgress: onReceiveProgress,
      options: options,
    ),
  );

  /// Sends a POST request with a JSON-encodable [data] body.
  Future<Response<dynamic>> post(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    bool authenticated = true,
    bool showLoader = true,
    CancelToken? cancelToken,
    void Function(int sent, int total)? onSendProgress,
    void Function(int received, int total)? onReceiveProgress,
  }) => _send(
    'POST',
    headers,
    authenticated,
    showLoader,
    (options, _) => dio.post<dynamic>(
      path,
      data: data,
      queryParameters: queryParameters,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
      options: options,
    ),
  );

  /// Sends a PATCH request.
  Future<Response<dynamic>> patch(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    bool authenticated = true,
    bool showLoader = true,
    CancelToken? cancelToken,
  }) => _send(
    'PATCH',
    headers,
    authenticated,
    showLoader,
    (options, _) => dio.patch<dynamic>(
      path,
      data: data,
      queryParameters: queryParameters,
      cancelToken: cancelToken,
      options: options,
    ),
  );

  /// Sends a PUT request.
  Future<Response<dynamic>> put(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    bool authenticated = true,
    bool showLoader = true,
    CancelToken? cancelToken,
  }) => _send(
    'PUT',
    headers,
    authenticated,
    showLoader,
    (options, _) => dio.put<dynamic>(
      path,
      data: data,
      queryParameters: queryParameters,
      cancelToken: cancelToken,
      options: options,
    ),
  );

  /// Sends a DELETE request.
  Future<Response<dynamic>> delete(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    bool authenticated = true,
    bool showLoader = true,
    CancelToken? cancelToken,
  }) => _send(
    'DELETE',
    headers,
    authenticated,
    showLoader,
    (options, _) => dio.delete<dynamic>(
      path,
      data: data,
      queryParameters: queryParameters,
      cancelToken: cancelToken,
      options: options,
    ),
  );

  /// Uploads [data] as `multipart/form-data`.
  ///
  /// [timeout] overrides the client's send timeout for this request, which
  /// large uploads usually need. Uploads are never retried after a failure,
  /// but are resent once after a token refresh.
  Future<Response<dynamic>> postFormData(
    String path, {
    required FormData data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    bool authenticated = true,
    bool showLoader = true,
    Duration? timeout,
    CancelToken? cancelToken,
    void Function(int sent, int total)? onSendProgress,
    void Function(int received, int total)? onReceiveProgress,
  }) => _send(
    'POST',
    headers,
    authenticated,
    showLoader,
    (options, attempt) => dio.post<dynamic>(
      path,
      data: attempt == 0 ? data : data.clone(),
      queryParameters: queryParameters,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
      options: options.copyWith(
        contentType: Headers.multipartFormDataContentType,
        sendTimeout: timeout,
      ),
    ),
  );

  Future<Response<dynamic>> _send(
    String method,
    Map<String, dynamic>? headers,
    bool authenticated,
    bool showLoader,
    Future<Response<dynamic>> Function(Options options, int attempt) call,
  ) async {
    if (showLoader) {
      _requestStarted();
    }
    try {
      var attempt = 0;
      var retries = 0;
      var refreshed = false;
      while (true) {
        final token = authenticated ? await tokenProvider?.call() : null;
        final options = _options(headers, token, showLoader);
        Response<dynamic>? response;
        DioException? failure;
        try {
          response = await call(options, attempt++);
        } on DioException catch (error) {
          failure = error;
        }

        final status = response?.statusCode ?? failure?.response?.statusCode;
        if (authenticated && status == 401) {
          if (!refreshed && await _renew(token)) {
            refreshed = true;
            continue;
          }
          onSessionExpired?.call();
        } else if (failure != null &&
            retries < maxRetries &&
            _idempotent.contains(method) &&
            _isTransient(failure)) {
          retries++;
          await Future<void>.delayed(retryDelay * retries);
          continue;
        }

        if (failure != null) {
          throw failure;
        }
        return response!;
      }
    } finally {
      if (showLoader) {
        _requestFinished();
      }
    }
  }

  Future<bool> _renew(String? sentToken) async {
    final refresh = onTokenRefresh;
    if (refresh == null) {
      return false;
    }
    final current = await tokenProvider?.call();
    if (current != null && current.isNotEmpty && current != sentToken) {
      return true;
    }
    return _refreshing ??= _refresh(refresh);
  }

  Future<bool> _refresh(TokenRefresher refresh) async {
    try {
      return await refresh();
    } catch (error) {
      logger?.call('✗ token refresh failed: $error');
      return false;
    } finally {
      _refreshing = null;
    }
  }

  static const Set<String> _idempotent = {'GET', 'HEAD', 'PUT', 'DELETE'};

  static bool _isTransient(DioException error) => switch (error.type) {
    .connectionTimeout ||
    .sendTimeout ||
    .receiveTimeout ||
    .connectionError => true,
    .badResponse => const {502, 503, 504}.contains(error.response?.statusCode),
    _ => false,
  };

  Options _options(
    Map<String, dynamic>? headers,
    String? token,
    bool showLoader,
  ) {
    final merged = <String, dynamic>{...?headers};
    // Omit the header entirely when signed out; sending "Bearer null"
    // reads as a malformed token rather than as no token at all.
    if (token != null && token.isNotEmpty) {
      merged['Authorization'] = 'Bearer $token';
    }
    return Options(
      headers: merged,
      extra: <String, dynamic>{_showLoaderKey: showLoader},
    );
  }

  void _requestStarted() {
    if (_inFlight++ == 0) {
      onLoadingChanged?.call(true);
    }
  }

  void _requestFinished() {
    if (_inFlight > 0 && --_inFlight == 0) {
      onLoadingChanged?.call(false);
    }
  }
}

const String _showLoaderKey = 'base_api_client.showLoader';
const String _countedKey = 'base_api_client.counted';

/// Drives the loading signal and the logger for one [BaseApiClient].
class _LifecycleInterceptor extends Interceptor {
  _LifecycleInterceptor(this.client);

  final BaseApiClient client;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (options.extra[_showLoaderKey] != false) {
      options.extra[_countedKey] = true;
      client._requestStarted();
    }
    client.logger?.call('→ ${options.method} ${options.uri}');
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    _settle(response.requestOptions);
    client.logger?.call(
      '← ${response.statusCode} ${response.requestOptions.method} '
      '${response.requestOptions.uri}\n${response.data}',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _settle(err.requestOptions);
    client.logger?.call(
      '✗ ${err.type.name} ${err.requestOptions.method} '
      '${err.requestOptions.uri}\n'
      '${err.response?.statusCode ?? ''} ${err.response?.data ?? err.message}',
    );
    handler.next(err);
  }

  /// Balances exactly one [_requestStarted] per request, whichever way it ends.
  void _settle(RequestOptions options) {
    if (options.extra.remove(_countedKey) == true) {
      client._requestFinished();
    }
  }
}
