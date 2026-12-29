import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/services/router/app_route_url_codec.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../fakes/fake_feature_flags_repo.dart';
import '../../../fakes/fake_logging_service.dart';

void main() {
  final codec = AppRouteUrlCodec(
    featureFlags: FakeFeatureFlagsRepo(),
    loggingService: FakeLoggingService(),
  );
  final home = AppRoute.home;

  group('opening an address', () {
    test('that is unknown shows the not-found page above home', () {
      final address = Uri(path: '/no_such_page');

      expect(codec.decode(address), [home, NotFoundRoute(address)]);
    });

    test("of a record's page without its id shows the not-found page", () {
      final address = Uri(path: ViewPersonRoute.routePath);

      expect(codec.decode(address), [home, NotFoundRoute(address)]);
    });

    test('of local authentication for an unknown screen unlocks nothing', () {
      final address = Uri(
        path: BiometricsAuthRoute.routePath,
        queryParameters: {'next': '/no_such_page'},
      );

      expect(codec.decode(address), [const BiometricsAuthRoute()]);
    });

    test(
      'of local authentication that unlocks another lock screen unlocks nothing',
      () {
        final address = Uri(
          path: BiometricsAuthRoute.routePath,
          queryParameters: {
            'next': codec.encode([
              const BiometricsAuthRoute(next: ManageUsersRoute()),
            ]).toString(),
          },
        );

        expect(codec.decode(address), [const BiometricsAuthRoute()]);
      },
    );

    test('whose query is not valid UTF-8 shows the not-found page', () {
      final address = Uri.parse('${ViewPersonRoute.routePath}?id=%FF');

      expect(codec.decode(address), [home, NotFoundRoute(address)]);
    });
  });
}
