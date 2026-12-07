import 'package:flutter/material.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';

class Validators {
  Validators._();

  static final RegExp _email = RegExp(r'^[\w.+\-]+@([\w\-]+\.)+[\w\-]{2,}$');

  /// Whitespace plus invisible direction / zero-width marks. Arabic keyboards
  /// often insert U+200F (RLM) or U+200E (LRM) around Latin text such as an
  /// email, which looks fine on screen but fails validation and login.
  static final RegExp invisibleChars = RegExp(
    '[\\s\\u0000-\\u001F\\u007F\u200B-\u200F\u202A-\u202E\u2066-\u2069\uFEFF\u00A0]',
  );

  /// ASCII control characters (NUL, etc). Some Android keyboards / autofill
  /// append a stray U+0000 to password fields, which makes a correct password
  /// fail on the server.
  static final RegExp controlChars = RegExp('[\\u0000-\\u001F\\u007F]');

  /// Direction / zero-width marks only (NOT normal spaces).
  static final RegExp invisibleMarks = RegExp(
    '[\\u200B-\\u200F\\u202A-\\u202E\\u2066-\\u2069\\uFEFF]',
  );

  /// Strips invisible direction marks that Arabic keyboards can inject into a
  /// Latin password, without touching real characters or spaces.
  static String cleanSecret(String value) =>
      value.replaceAll(invisibleMarks, '').replaceAll(controlChars, '');

  /// Removes every whitespace / invisible character from an email.
  static String cleanEmail(String value) =>
      value.replaceAll(invisibleChars, '');

  static final RegExp _phone = RegExp(r'^01[0125][0-9]{8}$');
  static final RegExp _nationalId = RegExp(r'^[23][0-9]{13}$');

  static String? _empty(String? value, AppStrings strings) {
    if (value == null || value.trim().isEmpty) return strings.fieldRequired;
    return null;
  }

  static FormFieldValidator<String> notEmpty(AppStrings strings) {
    return (value) => _empty(value, strings);
  }

  static FormFieldValidator<String> email(AppStrings strings) {
    return (value) {
      final empty = _empty(value, strings);
      if (empty != null) return empty;
      return _email.hasMatch(cleanEmail(value!)) ? null : strings.invalidEmail;
    };
  }

  static FormFieldValidator<String> phone(AppStrings strings) {
    return (value) {
      final empty = _empty(value, strings);
      if (empty != null) return empty;
      return _phone.hasMatch(value!.trim()) ? null : strings.invalidPhone;
    };
  }

  static FormFieldValidator<String> nationalId(AppStrings strings) {
    return (value) {
      final empty = _empty(value, strings);
      if (empty != null) return empty;
      return _nationalId.hasMatch(value!.trim())
          ? null
          : strings.invalidNationalId;
    };
  }

  static FormFieldValidator<String> password(AppStrings strings) {
    return (value) {
      final empty = _empty(value, strings);
      if (empty != null) return empty;
      return value!.length >= 8 ? null : strings.passwordTooShort;
    };
  }

  static FormFieldValidator<String> confirmPassword(
    TextEditingController password,
    AppStrings strings,
  ) {
    return (value) {
      final empty = _empty(value, strings);
      if (empty != null) return empty;
      return value == password.text ? null : strings.passwordsMismatch;
    };
  }
}
