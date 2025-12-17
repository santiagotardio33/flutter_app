/// Estado base para el patrón MVI
abstract class BaseState {
  const BaseState();
}

/// Estado inicial
class InitialState extends BaseState {
  const InitialState();
}

/// Estado de carga
class LoadingState extends BaseState {
  const LoadingState();
}

/// Estado de éxito
class SuccessState<T> extends BaseState {
  final T data;
  const SuccessState(this.data);
}

/// Estado de error
class ErrorState extends BaseState {
  final String message;
  const ErrorState(this.message);
}

