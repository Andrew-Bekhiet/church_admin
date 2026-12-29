import 'dart:async';

import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:flutter/foundation.dart';

class RouterRefreshStream with ChangeNotifier {
  static RouterRefreshStream get I =>
      globalProviderContainer.read(routerRefreshStreamProvider);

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
