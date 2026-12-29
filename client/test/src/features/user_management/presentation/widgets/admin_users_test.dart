import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/services/router/viewable_object_service.dart';
import 'package:church_admin/src/features/entity_kit/application/image_url_cache_service.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/image_object_widget.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_widget.dart';
import 'package:church_admin/src/features/history/data/models/last_recorded_by_info.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/presentation/widgets/admin_users.dart';
import 'package:church_admin/src/features/user_management/presentation/widgets/admin_users_remaining_admins.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import '../../../../shown_texts.dart';
import '../../../../test_provider_scope.dart';
import 'admin_users_test.mocks.dart';

@GenerateNiceMocks([
  MockSpec<PaginatableStreamBase<LastRecordedByInfo>>(),
  MockSpec<ViewableObjectService>(),
  MockSpec<ImageUrlCacheService>(),
])
void main() {
  setUp(_setUp);
  tearDown(resetGlobalProviderContainer);

  group('AdminUsers =>', () {
    testWidgets('Displays at most 7 users', (tester) async {
      final users = List.generate(
        10,
        (i) => User(uid: 'uid$i', name: 'name$i'),
      );

      await tester.pumpWidget(
        TestProviderScope(
          child: TranslationProvider(
            child: MaterialApp(
              home: Scaffold(
                body: AdminUsers(users: users),
              ),
            ),
          ),
        ),
      );

      expect(find.byType(AdminUsers), findsOneWidget);
      expect(find.byType(ImageObjectWidget), findsNWidgets(7));
      expect(
        tester.textIn(find.byKey(AdminUsersRemainingAdminsKeys.count)),
        '+4',
      );
    });

    testWidgets('Displays all when <= 7', (tester) async {
      final users = List.generate(5, (i) => User(uid: 'uid$i', name: 'name$i'));

      await tester.pumpWidget(
        TestProviderScope(
          child: TranslationProvider(
            child: MaterialApp(
              home: Scaffold(
                body: AdminUsers(users: users),
              ),
            ),
          ),
        ),
      );

      expect(find.byType(AdminUsers), findsOneWidget);
      expect(find.byType(ImageObjectWidget), findsNWidgets(5));
      expect(find.byKey(AdminUsersRemainingAdminsKeys.count), findsNothing);
    });

    testWidgets('Shows remaining in dialog', (tester) async {
      final users = List.generate(5, (i) => User(uid: 'uid$i', name: 'name$i'));

      await tester.pumpWidget(
        TestProviderScope(
          child: TranslationProvider(
            child: MaterialApp(
              home: Scaffold(
                body: AdminUsers(users: users),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(AdminUsers));
      await tester.pumpAndSettle();

      expect(find.byType(Dialog), findsOneWidget);
      expect(
        find.byType(ViewableObjectWidget<User>, skipOffstage: false),
        findsNWidgets(5),
      );
    });
  });
}

void _setUp() {
  final overrides = [
    _setUpViewableObjectService(),
    _setUpMockImageUrlService(),
  ];

  initGlobalProviderContainer(overrides);
}

Override _setUpViewableObjectService() {
  provideDummy<IconData>(Symbols.person);

  final viewableObjectService = MockViewableObjectService();

  when(
    viewableObjectService.getDefaultIconFor<Person>(any),
  ).thenReturn(Symbols.person);

  return viewableObjectServiceProvider.overrideWithValue(viewableObjectService);
}

Override _setUpMockImageUrlService() {
  return imageUrlCacheServiceProvider.overrideWithValue(
    MockImageUrlCacheService(),
  );
}
