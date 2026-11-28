class ApiConfig {
  ApiConfig._();

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration sendTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);

  static const int maxRetries = 2;
  static const Duration retryBaseDelay = Duration(milliseconds: 400);

  static const int maxServerMessageLength = 200;

  static const String _pins = String.fromEnvironment('PINNED_SHA256');

  static List<String> get pinnedSha256 {
    if (_pins.isEmpty) return const [];
    return _pins
        .split(',')
        .map((pin) => pin.trim().toLowerCase().replaceAll(':', ''))
        .where((pin) => pin.isNotEmpty)
        .toList();
  }
}
