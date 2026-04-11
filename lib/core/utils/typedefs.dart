import 'package:focusflow/core/error/failures.dart';
import 'package:fpdart/fpdart.dart';

/// Standard result type for use cases.
/// Left = Failure, Right = Success value.
typedef ResultFuture<T> = Future<Either<Failure, T>>;

/// Synchronous result type.
typedef ResultSync<T> = Either<Failure, T>;

/// For void-returning operations that can fail.
typedef ResultVoid = ResultFuture<void>;

/// JSON map alias.
typedef JsonMap = Map<String, dynamic>;
