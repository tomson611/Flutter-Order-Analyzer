import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  const Failure([List properties = const <dynamic>[]]);

  @override
  List<Object> get props => [];
}

class ServerFailure extends Failure {
  final String message;

  const ServerFailure(this.message);

  @override
  List<Object> get props => [message];
}

class NetworkFailure extends Failure {
  final String message;

  const NetworkFailure(this.message);

  @override
  List<Object> get props => [message];
}

class AIFailure extends Failure {
  final String message;

  const AIFailure(this.message);

  @override
  List<Object> get props => [message];
}

class ConfigurationFailure extends Failure {
  final String message;

  const ConfigurationFailure(this.message);

  @override
  List<Object> get props => [message];
}