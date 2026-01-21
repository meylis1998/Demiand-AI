import 'package:demiand_ai/core/error/failures.dart';
import 'package:fpdart/fpdart.dart';

/// Base class for use cases that return a value
abstract class UseCase<Type, Params> {
  /// Executes the use case
  Future<Either<Failure, Type>> call(Params params);
}

/// Base class for use cases that don't require parameters
abstract class UseCaseNoParams<Type> {
  /// Executes the use case
  Future<Either<Failure, Type>> call();
}

/// Base class for stream-based use cases
abstract class StreamUseCase<Type, Params> {
  /// Executes the use case and returns a stream
  Stream<Either<Failure, Type>> call(Params params);
}

/// Base class for stream-based use cases without parameters
abstract class StreamUseCaseNoParams<Type> {
  /// Executes the use case and returns a stream
  Stream<Either<Failure, Type>> call();
}

/// Use case parameter that represents no parameters
class NoParams {
  /// Creates NoParams
  const NoParams();
}
