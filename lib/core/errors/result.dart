import 'package:equatable/equatable.dart';
import 'failures.dart';

/// A Result type that represents either success or failure
/// Inspired by functional programming's Either type
sealed class Result<T> extends Equatable {
  const Result();

  /// Creates a successful result
  factory Result.success(T data) = Success<T>;

  /// Creates a failed result
  factory Result.failure(Failure failure) = Failed<T>;

  /// Returns true if this is a success
  bool get isSuccess => this is Success<T>;

  /// Returns true if this is a failure
  bool get isFailure => this is Failed<T>;

  /// Transforms the success value
  Result<R> map<R>(R Function(T data) transform) {
    return switch (this) {
      Success<T>(:final data) => Result.success(transform(data)),
      Failed<T>(:final failure) => Result.failure(failure),
    };
  }

  /// Executes the appropriate callback based on result type
  R fold<R>({
    required R Function(T data) onSuccess,
    required R Function(Failure failure) onFailure,
  }) {
    return switch (this) {
      Success<T>(:final data) => onSuccess(data),
      Failed<T>(:final failure) => onFailure(failure),
    };
  }

  /// Gets the success value or throws
  T getOrThrow() {
    return switch (this) {
      Success<T>(:final data) => data,
      Failed<T>(:final failure) => throw Exception(failure.message),
    };
  }

  /// Gets the success value or returns a default
  T getOrElse(T defaultValue) {
    return switch (this) {
      Success<T>(:final data) => data,
      Failed<T>() => defaultValue,
    };
  }
}

/// Success case of Result
final class Success<T> extends Result<T> {
  final T data;

  const Success(this.data);

  @override
  List<Object?> get props => [data];
}

/// Failure case of Result
final class Failed<T> extends Result<T> {
  final Failure failure;

  const Failed(this.failure);

  @override
  List<Object?> get props => [failure];
}
