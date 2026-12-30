import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/features/meetings/domain/models/group.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/user_management/data/models/admin_on_data.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:church_admin/src/features/user_management/presentation/widgets/admin_on_data_indicator.dart';
import 'package:church_admin/src/features/user_management/presentation/widgets/edit_user_admin_scope_widget.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../fakes/fake_object_icons.dart';
import '../../../../fakes/mock_image_url_cache_service.dart';
import '../../../../test_provider_scope.dart';
import '../../../../utils.dart';
import '../../support/admin_scope_fixture.dart';

void main() {
  const permissionId = 'permission-id';
  const service = Service(id: 'service', name: 'خدمة');
  const group$ = Group(id: 'group', name: 'مجموعة');

  setUp(
    () => initGlobalProviderContainer([
      viewableObjectServiceProvider.overrideWithValue(FakeObjectIcons()),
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
    final everyPermission = AdminScopeFixture.withEveryPermission(
      service,
    ).toAdminOnData(permissionId: permissionId);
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
      everyPermission: const {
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
          TestProviderScope(
            child: TranslationProvider(
              child: MaterialApp(
                home: AdminOnDataIndicator(adminOnData: scope),
              ),
            ),
          ),
        );

        expect(
          UserPermission.values.where(
            (permission) => tester.any(
              find.byKey(AdminOnDataIndicatorKeys.permissionFor(permission)),
            ),
          ),
          unorderedEquals(permissions),
        );
        expect(
          find.byKey(AdminOnDataIndicatorKeys.relatedFamilies),
          scope == everyPermission ? findsOneWidget : findsNothing,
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
      TestProviderScope(
        child: TranslationProvider(
          child: MaterialApp(
            home: Scaffold(
              body: Directionality(
                textDirection: TextDirection.rtl,
                child: EditUserAdminScopeWidget(
                  userAdminScope: AdminScopeFixture.withEveryPermission(
                    service,
                  ),
                  canGiveAttendanceExport: true,
                  onChanged: (_) {},
                  onDelete: () {},
                ),
              ),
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
