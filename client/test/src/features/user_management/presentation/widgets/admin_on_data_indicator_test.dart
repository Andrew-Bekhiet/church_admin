import 'package:church_admin/church_admin.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../fakes/mock_image_url_cache_service.dart';
import '../../../../utils.dart';

void main() {
  const permissionId = 'permission-id';
  const service = Service(id: 'service', name: 'خدمة');
  const group$ = Group(id: 'group', name: 'مجموعة');

  setUp(
    () => initGlobalProviderContainer([
      viewableObjectServiceProvider.overrideWithValue(_FakeObjectIcons()),
      imageUrlCacheServiceProvider.overrideWithValue(
        MockImageUrlCacheService(),
      ),
    ]),
  );

  tearDown(defaultTearDown);

  group('the icons of a scope', () {
    const onlySeesData = {UserPermission.readAllData};
    const seesDataAndExportsAttendance = {
      UserPermission.readAllData,
      UserPermission.exportAllAttendance,
    };
    final iconsByScope = <AdminOnData, Set<UserPermission>>{
      const AdminOnData(permissionId: permissionId, service: service):
          onlySeesData,
      const AdminOnData(
        permissionId: permissionId,
        service: service,
        serviceAllowExportAttendance: true,
      ): seesDataAndExportsAttendance,
      const AdminOnData(permissionId: permissionId, group: group$):
          onlySeesData,
      const AdminOnData(
        permissionId: permissionId,
        group: group$,
        groupAllowExportAttendance: true,
      ): seesDataAndExportsAttendance,
      _everyPermissionOn(
        service,
      ).toAdminOnData(permissionId: permissionId): const {
        UserPermission.readAllData,
        UserPermission.writeAllData,
        UserPermission.manageAllUsers,
        UserPermission.exportAllData,
        UserPermission.exportAllAttendance,
        UserPermission.recordAllAttendance,
        UserPermission.recordAllServantsAttendance,
      },
    };

    for (final MapEntry(key: scope, value: permissions)
        in iconsByScope.entries) {
      final container = scope.service == null ? 'group' : 'service';
      final names = permissions.map((permission) => permission.name).join(', ');

      testWidgets('on a $container are $names', (tester) async {
        await tester.pumpWidget(
          MaterialApp(home: AdminOnDataIndicator(adminOnData: scope)),
        );

        expect(
          UserPermission.values.where(
            (permission) => tester.any(
              find.byKey(AdminOnDataIndicatorKeys.permission(permission)),
            ),
          ),
          unorderedEquals(permissions),
        );
      });
    }
  });

  testWidgets("a scope with every permission shows its whole name on a 360 dp "
      'screen', (tester) async {
    tester.view
      ..physicalSize = const Size(360, 780)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Directionality(
            textDirection: TextDirection.rtl,
            child: EditUserAdminScopeWidget(
              userAdminScope: _everyPermissionOn(service),
              onChanged: (_) {},
              onDelete: () {},
            ),
          ),
        ),
      ),
    );

    final scopeName = tester
        .renderObjectList<RenderParagraph>(
          find.descendant(
            of: find.byKey(EditUserAdminScopeWidgetKeys.scope(service.id)),
            matching: find.byType(RichText),
          ),
        )
        .firstWhere((text) => text.text.toPlainText() == service.name);
    expect(scopeName.didExceedMaxLines, isFalse);
    expect(
      scopeName.size.width,
      greaterThanOrEqualTo(
        scopeName.getMaxIntrinsicWidth(double.infinity).floorToDouble(),
      ),
    );
  });
}

UserAdminScope _everyPermissionOn(Service service) => UserAdminScope<Service>(
  object: service,
  canManageUsers: true,
  canWriteData: true,
  canExportData: true,
  canExportAttendance: true,
  canRecordAttendance: true,
  canRecordServantsAttendance: true,
  canWriteRelatedFamilies: true,
);

class _FakeObjectIcons extends Fake implements ViewableObjectService {
  @override
  void onTap(Viewable object) {}

  @override
  String? getFormattedValue(Viewable object, FieldMetadata? field) => null;

  @override
  IconData getDefaultIconFor<T extends Object>([T? imageObject]) =>
      Symbols.category;
}
