import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;
  final int? statusCode;

  const Failure(this.message, [this.statusCode]);

  @override
  List<Object?> get props => [message, statusCode];
}

class ServerFailure extends Failure {
  const ServerFailure(super.message, [super.statusCode]);
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'No internet connection', super.statusCode]);
}

class AuthFailure extends Failure {
  const AuthFailure(super.message, [super.statusCode = 401]);
}

class ValidationFailure extends Failure {
  final Map<String, dynamic>? errors;

  const ValidationFailure(super.message, [this.errors, super.statusCode = 422]);

  @override
  List<Object?> get props => [message, statusCode, errors];
}

class CacheFailure extends Failure {
  const CacheFailure(super.message);
}
