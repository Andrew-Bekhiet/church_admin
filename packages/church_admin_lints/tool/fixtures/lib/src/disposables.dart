import 'package:flutter/widgets.dart';

class Controller {
  // expect_lint: dispose_last
  void dispose() {}

  void other() {}
}

class GoodController {
  void other() {}

  void dispose() {}
}

class AsyncNotifier extends ChangeNotifier {
  void other() {}

  @override
  // expect_lint: dispose_returns_void
  Future<void> dispose() async {
    super.dispose();
  }
}

class AsyncListenable with ChangeNotifier {
  void other() {}

  @override
  // expect_lint: dispose_returns_void
  Future<void> dispose() async {
    super.dispose();
  }
}

class AsyncState extends State<StatefulWidget> {
  @override
  Widget build(BuildContext context) => const SizedBox();

  @override
  // expect_lint: dispose_returns_void
  Future<void> dispose() async {
    super.dispose();
  }
}

abstract interface class VoidDisposable {
  void dispose();
}

class FutureReturningVoidDisposable implements VoidDisposable {
  void other() {}

  @override
  // expect_lint: dispose_returns_void
  Future<void> dispose() => Future.value();
}

class SyncNotifier extends ChangeNotifier {
  void other() {}

  @override
  void dispose() {
    super.dispose();
  }
}

class OwnTeardownService {
  void other() {}

  Future<void> dispose() async {}
}

abstract interface class FutureDisposable {
  Future<void> dispose();
}

class FutureDisposableImpl implements FutureDisposable {
  void other() {}

  @override
  Future<void> dispose() async {}
}

class OverridingOwnTeardownService extends OwnTeardownService {
  @override
  Future<void> dispose() async {}
}

class EarlyDisposedState extends State<StatefulWidget> {
  @override
  Widget build(BuildContext context) => const SizedBox();

  @override
  // expect_lint: dispose_last
  void dispose() {
    super.dispose();
  }

  void other() {}
}
