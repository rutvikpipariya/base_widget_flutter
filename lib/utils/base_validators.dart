/// [BaseValidators]: ready-made `TextFormField` validators with your own
/// messages.
library;

import 'package:flutter/widgets.dart';

/// Builds `TextFormField` validators. Every message can be replaced.
///
/// ```dart
/// TextFormField(
///   validator: BaseValidators.email(
///     invalidMessage: 'That email does not look right',
///   ),
/// )
/// ```
///
/// Values are trimmed before they are checked.
abstract final class BaseValidators {
  static final RegExp _email = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );

  /// Fails when the value is empty.
  static FormFieldValidator<String> required({
    String message = 'This field is required',
  }) =>
      (value) => (value?.trim() ?? '').isEmpty ? message : null;

  /// Fails when the value is not an email address, or is empty and
  /// [isRequired] is true. An empty value passes when [isRequired] is false.
  static FormFieldValidator<String> email({
    bool isRequired = true,
    String requiredMessage = 'Please enter your email address',
    String invalidMessage = 'Please enter a valid email address',
  }) => (value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) {
      return isRequired ? requiredMessage : null;
    }
    return _email.hasMatch(email) ? null : invalidMessage;
  };

  /// Fails unless the value is exactly [length] digits, such as a phone
  /// number or a one-time code. An empty value passes when [isRequired] is
  /// false.
  static FormFieldValidator<String> digits({
    required int length,
    bool isRequired = true,
    String requiredMessage = 'This field is required',
    String? invalidMessage,
  }) {
    final pattern = RegExp('^[0-9]{$length}\$');
    return (value) {
      final digits = value?.trim() ?? '';
      if (digits.isEmpty) {
        return isRequired ? requiredMessage : null;
      }
      return pattern.hasMatch(digits)
          ? null
          : invalidMessage ?? 'Please enter $length digits';
    };
  }
}
