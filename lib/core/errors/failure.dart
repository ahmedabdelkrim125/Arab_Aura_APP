enum FailureType {
  noInternet,
  timeout,
  badRequest,
  unauthorized,
  forbidden,
  notFound,
  conflict,
  tooManyRequests,
  server,
  badCertificate,
  cancelled,
  parsing,
  storage,
  unknown,
}

class Failure {
  const Failure({required this.type, this.serverMessage, this.statusCode});

  final FailureType type;
  final String? serverMessage;
  final int? statusCode;
}
