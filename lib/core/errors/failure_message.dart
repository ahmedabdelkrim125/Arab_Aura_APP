import '../localization/app_strings.dart';
import '../widgets/app_snackbar.dart';
import 'failure.dart';

class FailureMessage {
  FailureMessage._();

  static const Set<FailureType> _serverMessageTypes = {
    FailureType.badRequest,
    FailureType.unauthorized,
    FailureType.forbidden,
    FailureType.notFound,
    FailureType.conflict,
  };

  static String message(AppStrings strings, Failure failure) {
    final server = failure.serverMessage;
    if (server != null &&
        strings.isArabic &&
        _serverMessageTypes.contains(failure.type)) {
      return server;
    }

    return switch (failure.type) {
      FailureType.noInternet => strings.errorNoInternet,
      FailureType.timeout => strings.errorTimeout,
      FailureType.badRequest => strings.errorBadRequest,
      FailureType.unauthorized => strings.errorUnauthorized,
      FailureType.forbidden => strings.errorForbidden,
      FailureType.notFound => strings.errorNotFound,
      FailureType.conflict => strings.errorConflict,
      FailureType.tooManyRequests => strings.errorTooManyRequests,
      FailureType.server => strings.errorServer,
      FailureType.badCertificate => strings.errorBadCertificate,
      FailureType.cancelled => strings.errorCancelled,
      FailureType.parsing => strings.errorParsing,
      FailureType.storage => strings.errorStorage,
      FailureType.unknown => strings.errorUnknown,
    };
  }

  static String title(AppStrings strings, Failure failure) {
    return switch (failure.type) {
      FailureType.noInternet => strings.snackNoInternetTitle,
      FailureType.timeout => strings.snackSlowTitle,
      _ => strings.snackErrorTitle,
    };
  }

  static SnackType snackType(Failure failure) {
    return switch (failure.type) {
      FailureType.noInternet ||
      FailureType.timeout ||
      FailureType.tooManyRequests => SnackType.warning,
      _ => SnackType.error,
    };
  }
}
