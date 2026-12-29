import 'dart:async';

import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/services/router/viewable_object_service.dart';
import 'package:church_admin/src/core/services/theming_service.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/entity_kit/application/image_url_cache_service.dart';
import 'package:church_admin/src/features/entity_kit/presentation/screens/view_object_details.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/chip_tab_bar.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/chip_tab_bar_persistent_header_delegate.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/image_object_widget.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/loading_floating_action_button.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_app_bar.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/places/domain/models/area.dart';
import 'package:church_admin/src/features/settings/application/user_preferences_service.dart';
import 'package:church_admin/src/features/settings/domain/theme_choice.dart';
import 'package:church_admin/src/features/user_management/data/models/permissions_set.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:riverpod/src/framework.dart';

import '../../../../material_ui_test_app.dart';
import '../../../../shown_texts.dart';
import 'view_object_details_test.mocks.dart';

late ProviderContainer container;

@GenerateNiceMocks(
  [
    MockSpec<UserPreferencesService>(),
    MockSpec<ImageUrlCacheService>(),
    MockSpec<ViewableObjectService>(),
    MockSpec<AuthBloc>(),
  ],
)
void main() {
  group(
    'ViewObjectDetails =>',
    () {
      setUp(_setUp);
      tearDown(resetGlobalProviderContainer);

      const area = Area(id: 'id', name: 'name', color: Colors.purple);

      group(
        'Structure',
        () {
          testWidgets(
            'Normal',
            (tester) async {
              await _pumpWidget(tester, area);

              expect(
                find.byKey(ViewObjectDetailsTestKeys.notFound),
                findsNothing,
              );
              expect(
                tester.textIn(find.byKey(ViewableObjectAppBarKeys.name)),
                area.name,
              );
              expect(
                find.descendant(
                  of: find.byType(ViewableObjectAppBar),
                  matching: find.byType(ImageObjectWidget),
                ),
                findsOneWidget,
              );
              expect(
                find.descendant(
                  of: find.byType(ViewObjectDetails<Area>),
                  matching: find.byKey(ViewObjectDetailsTestKeys.editButton),
                ),
                findsOneWidget,
              );
              expect(
                find.descendant(
                  of: find.byType(ViewObjectDetails<Area>),
                  matching: find.byKey(ViewObjectDetailsTestKeys.details),
                ),
                findsOneWidget,
              );
              expect(
                find.descendant(
                  of: find.byType(ViewObjectDetails<Area>),
                  matching: find.byType(ChipTabBar),
                ),
                findsOneWidget,
              );
              expect(
                find.descendant(
                  of: find.byType(ViewObjectDetails<Area>),
                  matching: find.byKey(ViewObjectDetailsTestKeys.personsTab),
                ),
                findsOneWidget,
              );
              expect(
                find.descendant(
                  of: find.byType(ViewObjectDetails<Area>),
                  matching: find.byKey(
                    ViewObjectDetailsTestKeys.floatingActionButton,
                  ),
                ),
                findsOneWidget,
              );
            },
          );

          testWidgets(
            'shows a progress button instead of the add button until the object has finished loading',
            (tester) async {
              final streamController = StreamController<Area?>();
              addTearDown(streamController.close);

              await _pumpWidget(
                tester,
                area,
                streamController: streamController,
              );

              expect(
                find.byKey(LoadingFloatingActionButtonKeys.self),
                findsOneWidget,
              );
              expect(
                find.byKey(ViewObjectDetailsTestKeys.floatingActionButton),
                findsNothing,
              );

              streamController.add(area);
              await tester.pump();

              expect(
                find.byKey(ViewObjectDetailsTestKeys.floatingActionButton),
                findsOneWidget,
              );
            },
          );

          testWidgets(
            'an object still on screen after its user signed out cannot be '
            'edited',
            (tester) async {
              when(container.read(authBlocProvider).currentUserData)
                  .thenReturn(null);

              await _pumpWidget(tester, area);

              expect(
                find.byKey(ViewObjectDetailsTestKeys.details),
                findsOneWidget,
              );
              expect(
                find.byKey(ViewObjectDetailsTestKeys.editButton),
                findsNothing,
              );
              expect(
                find.byKey(ViewObjectDetailsTestKeys.floatingActionButton),
                findsNothing,
              );
            },
          );

          testWidgets(
            "the object's color leaves the page in the app's theme",
            (tester) async {
              await _pumpWidget(tester, area);

              expect(
                Theme.of(
                  tester.element(find.byKey(ViewObjectDetailsTestKeys.details)),
                ).colorScheme.primary,
                ThemingService.getDefault(
                  isDark: false,
                  greatFeastTheme: false,
                ).colorScheme.primary,
              );
            },
          );

          testWidgets(
            'Deleted/Not Found',
            (tester) async {
              final streamController = StreamController<Area?>()..add(null);
              addTearDown(streamController.close);

              await _pumpWidget(
                tester,
                area,
                streamController: streamController,
              );

              expect(
                find.byKey(ViewObjectDetailsTestKeys.notFound),
                findsOneWidget,
              );
              expect(find.byKey(ViewableObjectAppBarKeys.name), findsNothing);
              expect(
                find.descendant(
                  of: find.byType(ViewableObjectAppBar),
                  matching: find.byKey(ImageObjectWidgetKeys.defaultIcon),
                ),
                findsNothing,
              );
              expect(
                find.descendant(
                  of: find.byType(ViewObjectDetails<Area>),
                  matching: find.byKey(ViewObjectDetailsTestKeys.editButton),
                ),
                findsNothing,
              );
              expect(
                find.descendant(
                  of: find.byType(ViewObjectDetails<Area>),
                  matching: find.byKey(ViewObjectDetailsTestKeys.details),
                ),
                findsNothing,
              );
              expect(
                find.descendant(
                  of: find.byType(ViewObjectDetails<Area>),
                  matching: find.byType(ChipTabBar),
                ),
                findsNothing,
              );
              expect(
                find.descendant(
                  of: find.byType(ViewObjectDetails<Area>),
                  matching: find.byKey(ViewObjectDetailsTestKeys.personsTab),
                ),
                findsNothing,
              );
              expect(
                find.descendant(
                  of: find.byType(ViewObjectDetails<Area>),
                  matching: find.byKey(
                    ViewObjectDetailsTestKeys.floatingActionButton,
                  ),
                ),
                findsNothing,
              );
            },
          );
        },
      );
    },
  );
}

Future<void> _pumpWidget(
  WidgetTester tester,
  Area area, {
  StreamController<Area?>? streamController,
  Size? size,
}) async {
  final surfaceSize = size ?? const Size(1080, 1920);
  final objectStreamController = streamController ?? StreamController<Area?>();

  if (streamController == null) {
    objectStreamController.add(area);
    addTearDown(objectStreamController.close);
  }

  tester.view
    ..physicalSize = surfaceSize
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialUiTestApp.withThemeAndLocale(
      child: ViewObjectDetails<Area>(
        object: area,
        objectId: area.id,
        objectStream: objectStreamController.stream,
        notFoundBuilder: (context) =>
            const Placeholder(key: ViewObjectDetailsTestKeys.notFound),
        editButtonBuilder: (context, person) => const Icon(
          Symbols.edit,
          key: ViewObjectDetailsTestKeys.editButton,
        ),
        detailsBuilder: (context, person) => const SliverToBoxAdapter(
          child: Placeholder(
            key: ViewObjectDetailsTestKeys.details,
            fallbackHeight: 70,
          ),
        ),
        sliverPersistentHeaderDelegate: ChipTabBarPersistentHeaderDelegate(
          tabs: [
            (
              label: 'المخدومين',
              icon: Symbols.person,
            ),
          ],
          viewableObjectService: container.read(viewableObjectServiceProvider),
        ),
        tabsContentBuilders: {
          Person: (context) =>
              const Placeholder(key: ViewObjectDetailsTestKeys.personsTab),
        },
        floatingActionButtonBuilder: (context, tabController, person) =>
            FloatingActionButton(
              key: ViewObjectDetailsTestKeys.floatingActionButton,
              child: const Icon(Symbols.add),
              onPressed: () {},
            ),
      ),
    ),
  );
  await tester.pump();
}

void _setUp() {
  container = initGlobalProviderContainer([
    _mockUserPreferencesService(),
    _mockImageUrlCacheService(),
    _mockViewableObjectService(),
    _mockAuthBloc(),
  ]);
}

Override _mockUserPreferencesService() {
  final mock = MockUserPreferencesService();

  when(mock.themeChoice).thenReturn(ThemeChoice.light);
  when(mock.greatFeastTheme).thenReturn(false);

  return userPreferencesServiceProvider.overrideWithValue(mock);
}

Override _mockImageUrlCacheService() {
  final mock = MockImageUrlCacheService();

  when(mock.getImageUrl(any)).thenAnswer((_) async => 'url');

  return imageUrlCacheServiceProvider.overrideWithValue(mock);
}

Override _mockViewableObjectService() {
  provideDummy<IconData>(Symbols.person);

  final mock = MockViewableObjectService();

  when(mock.getDefaultIconFor<Person>(any)).thenReturn(Symbols.person);

  return viewableObjectServiceProvider.overrideWithValue(mock);
}

Override _mockAuthBloc() {
  final mock = MockAuthBloc();

  when(mock.currentUserData).thenReturn(
    const User(
      uid: 'id',
      name: 'name',
      permissions: PermissionsSet.fromSet({UserPermission.writeAllData}),
    ),
  );

  return authBlocProvider.overrideWithValue(mock);
}

abstract final class ViewObjectDetailsTestKeys extends WidgetKeys {
  static const Key notFound = ValueKey((ViewObjectDetailsTestKeys, #notFound));
  static const Key editButton = ValueKey((
    ViewObjectDetailsTestKeys,
    #editButton,
  ));
  static const Key details = ValueKey((ViewObjectDetailsTestKeys, #details));
  static const Key personsTab = ValueKey((
    ViewObjectDetailsTestKeys,
    #personsTab,
  ));
  static const Key floatingActionButton = ValueKey((
    ViewObjectDetailsTestKeys,
    #floatingActionButton,
  ));
}
