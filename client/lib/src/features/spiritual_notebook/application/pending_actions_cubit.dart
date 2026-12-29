import 'package:flutter_bloc/flutter_bloc.dart';

/// The actions of a page that are on their way to the Core, each by a value
/// that names its control, so that the pressed control alone shows it.
class PendingActionsCubit extends Cubit<Set<Object>> {
  PendingActionsCubit() : super(const {});

  /// Sends [action] through [send] and holds it until that ends; nothing is
  /// sent while it is already held.
  Future<void> run(Object action, Future<void> Function() send) async {
    if (state.contains(action)) return;

    emit({...state, action});
    try {
      await send();
    } finally {
      if (!isClosed) emit({...state}..remove(action));
    }
  }
}
