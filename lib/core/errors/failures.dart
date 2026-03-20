/// Base class for all failures in the application
/// Follows the Either pattern for error handling
abstract class Failure {
  final String message;
  final String? code;

  const Failure({required this.message, this.code});

  @override
  String toString() => 'Failure(message: $message, code: $code)';
}

/// Failure for server-related errors
class ServerFailure extends Failure {
  const ServerFailure({required super.message, super.code});
}

/// Failure for cache-related errors
class CacheFailure extends Failure {
  const CacheFailure({required super.message, super.code});
}

/// Failure for network-related errors
class NetworkFailure extends Failure {
  const NetworkFailure({required super.message, super.code});
}

/// Failure for validation errors
class ValidationFailure extends Failure {
  const ValidationFailure({required super.message, super.code});
}
