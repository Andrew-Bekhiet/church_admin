import 'dart:async';

import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/features/data_entry/domain/models/area.dart';
import 'package:church_admin/src/features/data_entry/domain/models/street.dart';
import 'package:church_admin/src/features/maps/data/models/spatial.dart';
import 'package:church_admin/src/features/maps/domain/models/geomap_options.dart';
import 'package:church_admin/src/features/maps/presentation/widgets/edit_area_polygon_map.dart';
import 'package:church_admin/src/features/maps/presentation/widgets/edit_object_points_map.dart';
import 'package:church_admin/src/features/maps/presentation/widgets/edit_street_line_map.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import '../../../../fakes/fake_persons_dao.dart';
import '../../../../fakes/mock_database_service.dart';
import '../../../../material_ui_test_app.dart';
import '../../../../utils.dart';

void main() {
  const permissions = MethodChannel(
    'flutter.baseflow.com/permissions/methods',
  );
  const geolocator = MethodChannel('flutter.baseflow.com/geolocator');

  const first = Point(30.1, 31.2);
  const second = Point(30.1, 31.206);
  const third = Point(30.106, 31.206);

  late PathProviderPlatform originalPathProvider;

  setUp(() {
    originalPathProvider = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _PathProviderWithPendingCacheDirectory();

    final database = MockDatabaseService();
    when(() => database.persons).thenReturn(FakePersonsDAO());

    initGlobalProviderContainer([
      databaseServiceProvider.overrideWithValue(database),
      packageInfoPluginProvider.overrideWith(
        (_) => PackageInfo(
          appName: '',
          packageName: '',
          version: '',
          buildNumber: '',
        ),
      ),
    ]);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      ..setMockMethodCallHandler(
        permissions,
        (_) async => {
          Permission.locationWhenInUse.value: PermissionStatus.denied.index,
        },
      )
      ..setMockMethodCallHandler(geolocator, (_) async => false);
  });

  tearDown(() {
    PathProviderPlatform.instance = originalPathProvider;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      ..setMockMethodCallHandler(permissions, null)
      ..setMockMethodCallHandler(geolocator, null);
    defaultTearDown();
  });

  Future<void> pumpEditor(WidgetTester tester, Widget editor) async {
    await tester.pumpWidget(
      MaterialUiTestApp.withThemeAndLocale(child: editor),
    );
    await tester.pumpAndSettle();
  }

  Future<void> pumpAreaEditor(
    WidgetTester tester, {
    required Polygon? boundary,
    required void Function(Area) onSaved,
  }) async {
    final area = Area(id: 'shubra', name: 'شبرا', bounds: boundary);

    await pumpEditor(
      tester,
      EditAreaPolygonMap(
        initialArea: area,
        geomapOptions: GeomapOptions(
          layers: const {GeoMapLayer.areas},
          selectedAreas: {area},
        ),
        onSaved: onSaved,
      ),
    );
  }

  Future<void> tapSave(WidgetTester tester) async {
    await tester.tap(find.byKey(EditObjectPointsMapKeys.saveButton));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'a boundary left with two points is refused with a message',
    (tester) async {
      final savedAreas = <Area>[];
      await pumpAreaEditor(
        tester,
        boundary: const Polygon([first, second, third]),
        onSaved: savedAreas.add,
      );

      await tester.longPress(find.byKey(EditObjectPointsMapKeys.pointFor(1)));
      await tester.pumpAndSettle();
      await tapSave(tester);

      expect(savedAreas, isEmpty);
      expect(
        find.byKey(EditObjectPointsMapKeys.tooFewPointsMessage),
        findsOneWidget,
      );
    },
  );

  testWidgets('a boundary of one point is refused', (tester) async {
    final savedAreas = <Area>[];
    await pumpAreaEditor(
      tester,
      boundary: const Polygon([first]),
      onSaved: savedAreas.add,
    );

    await tapSave(tester);

    expect(savedAreas, isEmpty);
  });

  testWidgets('a boundary of three points is saved', (tester) async {
    final savedAreas = <Area>[];
    await pumpAreaEditor(
      tester,
      boundary: const Polygon([first, second, third]),
      onSaved: savedAreas.add,
    );

    await tapSave(tester);

    expect(savedAreas.single.bounds, const Polygon([first, second, third]));
  });

  testWidgets('adding the missing point lets a refused boundary be saved', (
    tester,
  ) async {
    final savedAreas = <Area>[];
    await pumpAreaEditor(
      tester,
      boundary: const Polygon([first, second]),
      onSaved: savedAreas.add,
    );
    await tapSave(tester);

    await tester.tapAt(const Offset(100, 150));
    await tester.pump(kDoubleTapTimeout);
    await tapSave(tester);

    expect(savedAreas.single.bounds?.coordinates, hasLength(3));
    expect(
      find.byKey(EditObjectPointsMapKeys.tooFewPointsMessage),
      findsNothing,
    );
  });

  testWidgets('an area without a boundary is saved', (tester) async {
    final savedAreas = <Area>[];
    await pumpAreaEditor(tester, boundary: null, onSaved: savedAreas.add);

    await tapSave(tester);

    expect(savedAreas.single.bounds, isNull);
  });

  testWidgets('a street of two points is saved', (tester) async {
    final savedStreets = <Street>[];
    const street = Street(
      id: 'nile',
      name: 'النيل',
      line: Line([first, second]),
    );
    await pumpEditor(
      tester,
      EditStreetLineMap(
        initialStreet: street,
        geomapOptions: GeomapOptions(
          layers: const {GeoMapLayer.streets},
          selectedStreets: {street},
        ),
        onSaved: savedStreets.add,
      ),
    );

    await tapSave(tester);

    expect(savedStreets.single.line, street.line);
  });
}

class _PathProviderWithPendingCacheDirectory extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  @override
  Future<String?> getApplicationCachePath() => Completer<String?>().future;
}
