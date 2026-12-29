import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/data_checks_dao.dart';
import 'package:church_admin/src/core/services/database_service.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/data_checks/domain/models/data_check.dart';
import 'package:church_admin/src/features/data_checks/presentation/widgets/data_check_indicator.dart';
import 'package:church_admin/src/features/data_checks/presentation/widgets/data_check_override_selector.dart';
import 'package:church_admin/src/features/data_checks/presentation/widgets/data_check_report_dialog.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_widget.dart';
import 'package:church_admin/src/features/families/domain/models/family.dart';
import 'package:church_admin/src/features/user_management/data/models/permissions_set.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../fakes/mock_viewable_object_service.dart';
import '../../../../test_provider_scope.dart';
import '../../../../utils.dart';

void main() {
  group('ViewableObjectWidget data check', () {
    final editableFamily = Family(
      id: 'family',
      name: 'عائلة',
      userCanEdit: true,
      dataCheck: DataCheck(familyId: 'family', completenessPercent: 50),
    );
    final readOnlyFamily = Family(
      id: 'family',
      name: 'عائلة',
      dataCheck: DataCheck(familyId: 'family', completenessPercent: 50),
    );

    late _MockAuthBloc authBloc;
    late MockViewableObjectService viewableObjects;

    setUp(() {
      authBloc = _MockAuthBloc();
      viewableObjects = MockViewableObjectService();
      for (final family in [editableFamily, readOnlyFamily]) {
        when(
          () => viewableObjects.getFormattedValue(family, any()),
        ).thenReturn(null);
      }
      final database = _MockDatabaseService();
      when(() => database.dataChecks).thenReturn(_MockDataChecksDAO());
      initGlobalProviderContainer([
        authBlocProvider.overrideWithValue(authBloc),
        databaseServiceProvider.overrideWithValue(database),
        viewableObjectServiceProvider.overrideWithValue(viewableObjects),
      ]);
    });
    tearDown(defaultTearDown);

    Future<void> openReportFor(WidgetTester tester, Family family) async {
      await tester.pumpWidget(
        TestProviderScope(
          child: TranslationProvider(
            child: MaterialApp(
              home: Scaffold(
                body: ViewableObjectWidget(
                  family,
                  photo: const SizedBox(),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byType(DataCheckIndicator));
      await tester.pumpAndSettle();
    }

    testWidgets(
      'a user holding the data checks permission can override an editable family',
      (tester) async {
        when(() => authBloc.currentUserData).thenReturn(
          const User(
            uid: 'uid',
            name: 'servant',
            permissions: PermissionsSet.fromSet({
              UserPermission.approved,
              UserPermission.changeDataChecks,
            }),
          ),
        );

        await openReportFor(tester, editableFamily);

        expect(
          find.byKey(DataCheckOverrideSelectorKeys.overrideButton),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'a user holding the data checks permission cannot override a family they cannot edit',
      (tester) async {
        when(() => authBloc.currentUserData).thenReturn(
          const User(
            uid: 'uid',
            name: 'servant',
            permissions: PermissionsSet.fromSet({
              UserPermission.approved,
              UserPermission.changeDataChecks,
            }),
          ),
        );

        await openReportFor(tester, readOnlyFamily);

        expect(find.byKey(DataCheckReportDialogKeys.dialog), findsOneWidget);
        expect(
          find.byKey(DataCheckOverrideSelectorKeys.overrideButton),
          findsNothing,
        );
      },
    );

    testWidgets(
      'a user without the data checks permission cannot override an editable family',
      (tester) async {
        when(() => authBloc.currentUserData).thenReturn(
          const User(
            uid: 'uid',
            name: 'servant',
            permissions: PermissionsSet.fromSet({
              UserPermission.approved,
              UserPermission.readAllData,
              UserPermission.writeAllData,
            }),
          ),
        );

        await openReportFor(tester, editableFamily);

        expect(find.byKey(DataCheckReportDialogKeys.dialog), findsOneWidget);
        expect(
          find.byKey(DataCheckOverrideSelectorKeys.overrideButton),
          findsNothing,
        );
      },
    );
  });
}

class _MockAuthBloc extends Mock implements AuthBloc {}

class _MockDatabaseService extends Mock implements DatabaseService {}

class _MockDataChecksDAO extends Mock implements DataChecksDAO {}
