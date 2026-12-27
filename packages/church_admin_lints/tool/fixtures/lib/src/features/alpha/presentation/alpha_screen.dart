import 'package:church_admin_lints_fixtures/src/core/providers.dart';
import 'package:church_admin_lints_fixtures/src/core/services/geocoder.dart';
import 'package:church_admin_lints_fixtures/src/core/services/tracker.dart';

class AlphaScreen {
  final Tracker tracker = Tracker.I;

  // expect_lint: avoid_service_locator
  final Geocoder geocoder = Geocoder.I;

  Object repositoryIn(Object context) =>
      // expect_lint: avoid_service_locator
      ProviderScope.containerOf(context, listen: false).read(Object);
}
