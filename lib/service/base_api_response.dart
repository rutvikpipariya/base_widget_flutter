/// [BaseApiResponse]: the common `{data, message, code}` envelope read from a
/// dio [Response].
library;

import 'package:base_widget_flutter/utils/safe_json.dart';
import 'package:dio/dio.dart';

/// The `data`, `message`, `code` and `extra` most JSON APIs wrap their
/// answers in, read safely from a dio [Response].
///
/// [BaseApiClient] returns dio's own [Response] so it works with any model
/// layer. When your API uses the common envelope, read it with
/// [BaseApiResponse.fromResponse]:
///
/// ```dart
/// final res = BaseApiResponse.fromResponse(await api.get('/v1/orders'));
/// if (res.isSuccess) {
///   final orders = SafeJson.asList(res.data);
/// } else {
///   showMessage(res.message ?? 'Something went wrong');
/// }
/// ```
///
/// When the body is a JSON object:
///
/// * [code] is its `code` (a number or numeric text). Without one, a
///   `success` value gives 200 when it is true (or `1`, `"true"`) and 400
///   otherwise. Without either,
///   the HTTP status is used.
/// * [data] is its `data` when the body has a `data`, `success` or `code`
///   key, otherwise the whole body.
/// * [message] is its `message` and [extra] its `extra`.
///
/// Any other body is put in [data] as it is, with the HTTP status as [code].
class BaseApiResponse {
  /// Creates a response from already-read parts.
  const BaseApiResponse({this.data, this.message, this.code, this.extra});

  /// Reads the envelope from [response]. Never throws.
  factory BaseApiResponse.fromResponse(Response<dynamic> response) {
    final body = SafeJson.asMap(response.data);
    if (body == null) {
      return BaseApiResponse(data: response.data, code: response.statusCode);
    }
    final hasEnvelope =
        body.containsKey('data') ||
        body.containsKey('success') ||
        body.containsKey('code');
    final code = body['code'] != null
        ? SafeJson.asInt(body['code'])
        : body['success'] != null
        ? (SafeJson.asBool(body['success']) == true ? 200 : 400)
        : null;
    return BaseApiResponse(
      data: hasEnvelope ? body['data'] : body,
      message: SafeJson.asString(body['message']),
      code: code ?? response.statusCode,
      extra: body['extra'],
    );
  }

  /// The payload.
  final dynamic data;

  /// The server's message, if any.
  final String? message;

  /// The result code: the body's own code, or the HTTP status.
  final int? code;

  /// Anything the server sent under `extra`.
  final dynamic extra;

  /// Whether [code] is in the 2xx range.
  bool get isSuccess {
    final value = code;
    return value != null && value >= 200 && value < 300;
  }
}
