import 'dart:async';

import 'failure.dart';

class Result<T> {
  const Result.failure(this._failure) : _success = null;

  const Result.success([this._success]) : _failure = null;

  factory Result.failureFromCatch(dynamic error, StackTrace stackTrace) {
    if (error is Failure) {
      return Result.failure(error);
    }

    return Result.failure(UnknownFailure(error, stackTrace));
  }

  static Future<Result<T>> capture<T>(
    FutureOr<Result<T>> Function() func,
  ) async {
    try {
      final result = func();

      if (result is Future) {
        final resolvedResult = await result;

        return resolvedResult;
      }

      return result;
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  final T? _success;

  final Failure? _failure;

  bool get isSuccess => _failure == null;

  bool get isFailure => _failure != null;

  T get success {
    return _success as T;
  }

  Failure get failure {
    return _failure!;
  }
}

extension ResultExtension on Object {
  Result<T> toResult<T>() {
    if (this is Failure) {
      return Result.failure(this as Failure);
    }

    return Result.success(this as T);
  }
}
