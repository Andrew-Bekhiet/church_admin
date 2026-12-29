import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream.dart';
import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream_response.dart';
import 'package:church_admin/src/core/domain/entity/viewable_with_id.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/message_providers.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/bulk_action.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/bulk_actions_registry.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/selection/list_selection_bar.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/selection/selection_aware_app_bar.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/selection/selection_aware_persistent_header_delegate.dart';
import 'package:church_admin/src/features/entity_kit/application/list_selection/list_selection_cubit.dart';
import 'package:church_admin/src/features/entity_kit/application/viewable_object_list_controller.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/list_selection_host.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_list.dart';
import 'package:church_admin/src/features/meetings/domain/models/group.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../fakes/fake_logging_service.dart';
import '../../../fakes/mock_viewable_object_service.dart';
import '../../../fakes/recording_analytics_provider.dart';
import '../../../test_provider_scope.dart';

class SelectionAwareAppBarHarness {
  static const screenTitle = 'عنوان الشاشة';

  final persons = [
    Person(id: 'p1', name: 'مينا'),
    Person(id: 'p2', name: 'مارك'),
    Person(id: 'p3', name: 'بيتر'),
  ];

  late RecordingAnalyticsProvider analytics;
  late FakeLoggingService logging;
  late ListSelectionCubit selection;
  late ViewableObjectListController listController;

  void setUp() {
    analytics = RecordingAnalyticsProvider();
    logging = FakeLoggingService();
    initGlobalProviderContainer([
      loggingServiceProvider.overrideWithValue(logging),
      viewableObjectServiceProvider.overrideWithValue(
        MockViewableObjectService(),
      ),
      analyticsServiceProvider.overrideWithValue(
        AnalyticsService([analytics], FakeLoggingService()),
      ),
      bulkActionsRegistryProvider.overrideWithValue(
        const BulkActionsRegistry([
          ShowNamesBulkAction(),
          RejectingBulkAction(),
        ]),
      ),
    ]);
  }

  Future<void> pumpScreenListing<T extends ViewableWithID>(
    WidgetTester tester,
    List<T> items, {
    bool hasPinnedTabsHeader = false,
    bool isPushedOverAnotherScreen = false,
    Stream<String?>? search,
  }) async {
    selection = ListSelectionCubit();
    final typedListController = ViewableObjectListController<T>(
      objectsPaginatableStream: PaginatableStream.simple(
        factory: (_) => Stream.value(PaginatableStreamResponse(data: items)),
      ),
      filterStream: search,
    );
    listController = typedListController;

    final list = ViewableObjectList<T>(
      objectsController: typedListController,
      selection: selection,
      itemsExpandable: true,
      itemBuilder: (context, item, config) => ListTile(
        key: SelectionAwareAppBarTestKeys.itemFor(item.id),
        title: Text(item.name),
        selected: config?.selected ?? false,
        onTap: () => config?.onTap?.call(item),
        onLongPress: () => config?.onLongPress?.call(item),
      ),
    );
    final screenAppBar = AppBar(
      title: const Text(
        screenTitle,
        key: SelectionAwareAppBarTestKeys.screenTitle,
      ),
    );

    final screen = ListSelectionHost(
      child: hasPinnedTabsHeader
          ? Scaffold(
              body: CustomScrollView(
                slivers: [
                  const SliverAppBar(
                    pinned: true,
                    title: Text(
                      screenTitle,
                      key: SelectionAwareAppBarTestKeys.screenTitle,
                    ),
                  ),
                  const SliverPersistentHeader(
                    pinned: true,
                    delegate: SelectionAwarePersistentHeaderDelegate(
                      TabsHeaderDelegate(),
                    ),
                  ),
                  SliverFillRemaining(child: list),
                ],
              ),
            )
          : Scaffold(
              appBar: SelectionAwareAppBar(child: screenAppBar),
              body: list,
            ),
    );

    if (isPushedOverAnotherScreen) {
      await tester.pumpWidget(
        TestProviderScope(
          child: TranslationProvider(
            child: const MaterialApp(
              home: Text(
                'previous',
                key: SelectionAwareAppBarTestKeys.previousScreen,
              ),
            ),
          ),
        ),
      );
      tester
          .state<NavigatorState>(find.byType(Navigator))
          .push(MaterialPageRoute<void>(builder: (_) => screen));
    } else {
      await tester.pumpWidget(
        TestProviderScope(
          child: TranslationProvider(
            child: MaterialApp(home: screen),
          ),
        ),
      );
    }
    await tester.pumpAndSettle();
  }

  String? selectedCount(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(ListSelectionBarKeys.selectedCount)).data;

  String? shownNames(WidgetTester tester) => tester
      .widget<Text>(find.byKey(SelectionAwareAppBarTestKeys.shownNames))
      .data;

  void testScreen(
    String description,
    Future<void> Function(WidgetTester tester) body,
  ) => testWidgets(description, (tester) async {
    await body(tester);

    await tester.pumpWidget(const SizedBox.shrink());
    unawaited(listController.dispose());
    unawaited(selection.close());
  });
}

class ShowNamesBulkAction extends BulkAction<Person> {
  @override
  String get key => 'show_names';

  @override
  String get label => 'عرض الأسماء';

  @override
  Widget get icon => const Icon(Symbols.list);

  const ShowNamesBulkAction();

  @override
  Future<void> run(BuildContext context, Set<Person> selected) =>
      showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          content: Text(
            selected.map((p) => p.name).join('، '),
            key: SelectionAwareAppBarTestKeys.shownNames,
          ),
        ),
      );
}

class RejectingBulkAction extends BulkAction<Group> {
  @override
  String get key => 'reject';

  @override
  String get label => 'رفض';

  @override
  Widget get icon => const Icon(Symbols.block);

  const RejectingBulkAction();

  @override
  Future<void> run(BuildContext context, Set<Group> selected) =>
      throw StateError('rejected before starting');
}

class TabsHeaderDelegate extends SliverPersistentHeaderDelegate {
  @override
  double get minExtent => kToolbarHeight - 6;

  @override
  double get maxExtent => kToolbarHeight * 1.2;

  const TabsHeaderDelegate();

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => const Text(
    'التبويبات',
    key: SelectionAwareAppBarTestKeys.tabsHeader,
  );

  @override
  bool shouldRebuild(TabsHeaderDelegate oldDelegate) => false;
}

abstract final class SelectionAwareAppBarTestKeys extends WidgetKeys {
  static const Key tabsHeader = ValueKey((
    SelectionAwareAppBarTestKeys,
    #tabsHeader,
  ));
  static const Key screenTitle = ValueKey((
    SelectionAwareAppBarTestKeys,
    #screenTitle,
  ));
  static const Key shownNames = ValueKey((
    SelectionAwareAppBarTestKeys,
    #shownNames,
  ));
  static const Key previousScreen = ValueKey((
    SelectionAwareAppBarTestKeys,
    #previousScreen,
  ));

  static Key itemFor(String id) =>
      ValueKey((SelectionAwareAppBarTestKeys, #itemFor, id));
}
