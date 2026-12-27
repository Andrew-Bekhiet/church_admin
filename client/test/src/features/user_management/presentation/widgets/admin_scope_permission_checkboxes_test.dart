import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../fakes/fake_object_icons.dart';
import '../../../../fakes/mock_auth_bloc.dart';
import '../../../../fakes/mock_image_url_cache_service.dart';
import '../../../../utils.dart';
import '../../support/admin_scope_fixture.dart';

void main() {
  group('the permissions of a scope', () {
    const exportAttendance =
        AdminScopePermissionCheckboxesKeys.exportAttendanceCheckbox;
    late List<UserAdminScope> changes;

    setUp(() {
      changes = [];
      initGlobalProviderContainer([
        viewableObjectServiceProvider.overrideWithValue(FakeObjectIcons()),
      ]);
    });

    tearDown(defaultTearDown);

    Future<void> showPermissionsOf(
      WidgetTester tester,
      ViewableWithID object,
    ) => tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: AdminScopePermissionCheckboxes(
              userAdminScope: switch (object) {
                final Service service => AdminScopeFixture.withoutPermissions(
                  service,
                ),
                final Group group => AdminScopeFixture.withoutPermissions(
                  group,
                ),
                final Area area => AdminScopeFixture.withoutPermissions(area),
                _ => throw ArgumentError.value(object),
              },
              objectLabel: object.name,
              canGiveAttendanceExport: true,
              onChanged: changes.add,
            ),
          ),
        ),
      ),
    );

    for (final object in [
      const Service(id: 'service', name: 'خدمة'),
      const Group(id: 'group', name: 'مجموعة'),
    ]) {
      testWidgets('on ${object.name} allow exporting attendance alone', (
        tester,
      ) async {
        await showPermissionsOf(tester, object);
        await tester.ensureVisible(find.byKey(exportAttendance));
        await tester.tap(find.byKey(exportAttendance));

        expect(changes.single.canExportAttendance, isTrue);
        expect(changes.single.canExportData, isFalse);
      });
    }

    testWidgets('on an area offer no attendance to export', (tester) async {
      await showPermissionsOf(tester, const Area(id: 'area', name: 'منطقة'));

      expect(find.byKey(exportAttendance), findsNothing);
    });
  });

  group('exporting the attendance of a service', () {
    const service = Service(id: 'service', name: 'خدمة');
    const exportAttendance =
        AdminScopePermissionCheckboxesKeys.exportAttendanceCheckbox;
    late MockAuthBloc authBloc;
    late List<List<AdminOnData>> changes;

    setUp(() {
      authBloc = MockAuthBloc();
      changes = [];
      initGlobalProviderContainer([
        authBlocProvider.overrideWithValue(authBloc),
        imageUrlCacheServiceProvider.overrideWithValue(
          MockImageUrlCacheService(),
        ),
        viewableObjectServiceProvider.overrideWithValue(FakeObjectIcons()),
      ]);
    });

    tearDown(defaultTearDown);

    Future<void> tapExportAttendance(
      WidgetTester tester, {
      required bool isGiven,
      required bool callerHasIt,
    }) async {
      when(() => authBloc.currentUserData).thenReturn(
        User(
          uid: 'caller',
          name: 'أمين الخدمة',
          adminOn: [
            AdminOnData(
              permissionId: 'caller-scope',
              service: service,
              serviceAdminOnUsers: true,
              serviceAllowEdit: true,
              serviceAllowExportAttendance: callerHasIt,
            ),
          ],
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: EditAdminOnDataWidget(
                adminOn: [
                  AdminOnData(
                    permissionId: 'edited-scope',
                    service: service,
                    serviceAllowExportAttendance: isGiven,
                  ),
                ],
                onAdminOnChanged: changes.add,
              ),
            ),
          ),
        ),
      );
      await tester.tap(
        find.byKey(EditUserAdminScopeWidgetKeys.scope(service.id)),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(exportAttendance));
      await tester.tap(find.byKey(exportAttendance));
    }

    testWidgets('is given by a manager who has it there', (tester) async {
      await tapExportAttendance(tester, isGiven: false, callerHasIt: true);

      expect(changes.single.single.serviceAllowExportAttendance, isTrue);
    });

    testWidgets('cannot be given by a manager who lacks it there', (
      tester,
    ) async {
      await tapExportAttendance(tester, isGiven: false, callerHasIt: false);

      expect(changes, isEmpty);
    });

    testWidgets('can be taken away by a manager who lacks it there', (
      tester,
    ) async {
      await tapExportAttendance(tester, isGiven: true, callerHasIt: false);

      expect(changes.single.single.serviceAllowExportAttendance, isFalse);
    });
  });
}
