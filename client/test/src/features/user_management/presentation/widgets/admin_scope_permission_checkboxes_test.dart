import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../utils.dart';

void main() {
  group('the permissions of a scope', () {
    const exportAttendance =
        AdminScopePermissionCheckboxesKeys.exportAttendanceCheckbox;
    late List<UserAdminScope> changes;

    setUp(() {
      changes = [];
      initGlobalProviderContainer([]);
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
                final Service service => _scopeOn(service),
                final Group group => _scopeOn(group),
                final Area area => _scopeOn(area),
                _ => throw ArgumentError.value(object),
              },
              objectLabel: object.name,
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
}

UserAdminScope<T> _scopeOn<T extends ViewableWithID>(T object) =>
    UserAdminScope<T>(
      object: object,
      canManageUsers: false,
      canWriteData: false,
      canExportData: false,
      canExportAttendance: false,
      canRecordAttendance: false,
      canRecordServantsAttendance: false,
      canWriteRelatedFamilies: false,
    );
