import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/features/maps/data/models/spatial.dart';
import 'package:church_admin/src/features/places/application/location_parsing_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fakes/fake_geocoder.dart';

void main() {
  const pyramids = Point(29.9776875, 31.1340625);
  const tahrirSquare = Point(30.0444375, 31.2356875);
  const downtownCairo = Point(30.05, 31.24);

  late _MockDio dio;
  late FakeGeocoder geocoder;

  setUp(() {
    dio = _MockDio();
    geocoder = FakeGeocoder();
    initGlobalProviderContainer([
      dioProvider.overrideWithValue(dio),
      geocoderProvider.overrideWithValue(geocoder),
    ]);
  });

  tearDown(resetGlobalProviderContainer);

  group('plus codes', () {
    test('a full plus code is its own location', () async {
      await expectLater(
        LocationParsingService(
          dio: dio,
          geocoder: geocoder,
        ).maybeParsePlusCode('7GXHX4HM+3J'),
        completion(_Locations.near(pyramids)),
      );
    });

    test(
      'a short plus code is the matching location nearest the reference',
      () async {
        await expectLater(
          LocationParsingService(
            dio: dio,
            geocoder: geocoder,
          ).maybeParsePlusCode(
            '26VP+Q7',
            reference: downtownCairo,
          ),
          completion(_Locations.near(tahrirSquare)),
        );
      },
    );

    test(
      'without a reference, a short plus code is the matching location nearest its locality',
      () async {
        geocoder.locationsByPlaceName['Cairo, Egypt'] = downtownCairo;

        await expectLater(
          LocationParsingService(
            dio: dio,
            geocoder: geocoder,
          ).maybeParsePlusCode(
            '26VP+Q7 Cairo, Egypt',
          ),
          completion(_Locations.near(tahrirSquare)),
        );
      },
    );

    test('the reference takes precedence over the locality', () async {
      geocoder.locationsByPlaceName['Alexandria'] = const Point(31.2, 29.92);

      await expectLater(
        LocationParsingService(
          dio: dio,
          geocoder: geocoder,
        ).maybeParsePlusCode(
          '26VP+Q7 Alexandria',
          reference: downtownCairo,
        ),
        completion(_Locations.near(tahrirSquare)),
      );
    });

    test(
      'a short plus code without a reference or a locality has no location',
      () async {
        await expectLater(
          LocationParsingService(
            dio: dio,
            geocoder: geocoder,
          ).maybeParsePlusCode('26VP+Q7'),
          completion(isNull),
        );
      },
    );

    test(
      'a Google Maps search link to a short plus code is the matching location nearest its locality',
      () async {
        geocoder.locationsByPlaceName['Cairo'] = downtownCairo;

        await expectLater(
          LocationParsingService(
            dio: dio,
            geocoder: geocoder,
          ).maybeParseLocationUri(
            Uri.parse('https://www.google.com/maps/search/26VP%2BQ7+Cairo'),
          ),
          completion(_Locations.near(tahrirSquare)),
        );
      },
    );

    test(
      'a pasted short plus code is the matching location nearest the reference',
      () async {
        await expectLater(
          LocationParsingService(
            dio: dio,
            geocoder: geocoder,
          ).maybeParseLocationUri(
            Uri.parse('26VP+Q7'),
            reference: downtownCairo,
          ),
          completion(_Locations.near(tahrirSquare)),
        );
      },
    );
  });
}

class _MockDio extends Mock implements Dio {
  void replyWithRedirect({required Uri from, required Uri to}) {
    when(
      () => getUri<void>(from, options: any(named: 'options')),
    ).thenAnswer(
      (_) async => Response<void>(
        requestOptions: RequestOptions(),
        redirects: [RedirectRecord(302, 'GET', to)],
      ),
    );
  }
}

abstract final class _Locations {
  static Matcher near(Point expected) => isA<Point>()
      .having(
        (location) => location.latitude,
        'latitude',
        closeTo(expected.latitude, 1e-9),
      )
      .having(
        (location) => location.longitude,
        'longitude',
        closeTo(expected.longitude, 1e-9),
      );
}
