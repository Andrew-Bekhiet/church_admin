import 'dart:async';

import 'package:riverpod/riverpod.dart';

abstract interface class Initializer {
  const Initializer();

  Future<void>? initialize(Ref ref);
}
