sealed class NotesException implements Exception {
  final String message;
  const NotesException(this.message);

  @override
  String toString() => '$runtimeType: $message';
}

class NetworkException extends NotesException {
  const NetworkException(super.message);
}

class ApiException extends NotesException {
  final int? statusCode;
  const ApiException(super.message, {this.statusCode});
}

class UnknownException extends NotesException {
  const UnknownException(super.message);
}
