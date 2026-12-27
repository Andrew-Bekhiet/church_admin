import 'package:church_admin_lints_fixtures/src/core/providers.dart';

class Geocoder {
  // expect_lint: avoid_service_locator
  static Geocoder get I => globalProviderContainer.read(Geocoder);
}
