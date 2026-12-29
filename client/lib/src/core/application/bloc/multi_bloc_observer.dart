import 'package:flutter_bloc/flutter_bloc.dart';

class MultiBlocObserver extends BlocObserver {
  final Set<BlocObserver> _observers;

  MultiBlocObserver() : _observers = {};

  void addObserver(BlocObserver observer) {
    _observers.add(observer);
  }

  void removeObserver(BlocObserver observer) {
    _observers.remove(observer);
  }

  @override
  void onCreate(BlocBase<Object?> bloc) {
    super.onCreate(bloc);

    for (final observer in _observers) {
      observer.onCreate(bloc);
    }
  }

  @override
  void onChange(BlocBase<Object?> bloc, Change<Object?> change) {
    super.onChange(bloc, change);

    for (final observer in _observers) {
      observer.onChange(bloc, change);
    }
  }

  @override
  void onEvent(Bloc<Object?, Object?> bloc, Object? event) {
    super.onEvent(bloc, event);

    for (final observer in _observers) {
      observer.onEvent(bloc, event);
    }
  }

  @override
  void onTransition(
    Bloc<Object?, Object?> bloc,
    Transition<Object?, Object?> transition,
  ) {
    super.onTransition(bloc, transition);

    for (final observer in _observers) {
      observer.onTransition(bloc, transition);
    }
  }

  @override
  void onError(BlocBase<Object?> bloc, Object error, StackTrace stackTrace) {
    super.onError(bloc, error, stackTrace);

    for (final observer in _observers) {
      observer.onError(bloc, error, stackTrace);
    }
  }

  @override
  void onClose(BlocBase<Object?> bloc) {
    super.onClose(bloc);

    for (final observer in _observers) {
      observer.onClose(bloc);
    }
  }
}
