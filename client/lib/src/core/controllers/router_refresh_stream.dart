import 'dart:async';

import 'package:flutter/foundation.dart';

class RouterRefreshStream with ChangeNotifier {
  late final StreamSubscription<void> _listener;

  RouterRefreshStream(Stream<void> stream) {
    notifyListeners();
    _listener = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  @override
  void dispose() {
    unawaited(_listener.cancel());

    super.dispose();
  }
}
