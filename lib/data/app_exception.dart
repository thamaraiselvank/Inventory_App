/// A business-rule error with a message that can be shown to the user as is.
class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}
