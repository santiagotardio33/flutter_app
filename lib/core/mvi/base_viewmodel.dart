import 'package:flutter/foundation.dart';
import 'base_state.dart';
import 'base_intent.dart';

/// ViewModel base para el patrón MVI
abstract class BaseViewModel extends ChangeNotifier {
  BaseState _state = const InitialState();
  
  BaseState get state => _state;
  
  bool get isLoading => _state is LoadingState;
  bool get isError => _state is ErrorState;
  bool get isSuccess => _state is SuccessState;
  
  void setState(BaseState newState) {
    _state = newState;
    notifyListeners();
  }
  
  void setLoading() {
    setState(const LoadingState());
  }
  
  void setSuccess<T>(T data) {
    setState(SuccessState(data));
  }
  
  void setError(String message) {
    setState(ErrorState(message));
  }
  
  /// Procesa un intent
  Future<void> processIntent(BaseIntent intent);
  
  @override
  void dispose() {
    super.dispose();
  }
}

