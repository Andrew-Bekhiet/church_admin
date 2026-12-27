import 'package:church_admin_lints_fixtures/src/core/providers.dart';

class Tracker {
  static Tracker get I => globalProviderContainer.read(Tracker);
}
