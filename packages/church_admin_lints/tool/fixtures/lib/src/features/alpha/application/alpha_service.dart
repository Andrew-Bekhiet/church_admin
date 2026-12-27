import 'package:church_admin_lints_fixtures/src/core/services/tracker.dart';

class AlphaService {
  final Tracker _tracker;

  Tracker get tracker => _tracker;

  // expect_lint: avoid_service_locator
  AlphaService({Tracker? tracker}) : _tracker = tracker ?? Tracker.I;
}
