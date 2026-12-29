// ignore_for_file: avoid-returning-widgets
import 'dart:async';

import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/widgets/lazy_tab_page.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/list_arrangement.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/order_by.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/queryable_type.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/selection/selection_aware_persistent_header_delegate.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/viewable_with_id_and_image.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/list_selection_host.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/loading_floating_action_button.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_app_bar.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/settings/application/user_preferences_service.dart';
import 'package:church_admin/src/features/settings/domain/order_by_preference_key.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sliver_tools/sliver_tools.dart';

typedef WidgetBuilderWithObject<T> = WBuilderWithObject<T, Widget>;

typedef WBuilderWithObject<T, W extends Widget> = W Function(
  BuildContext context,
  T object,
);

class ViewObjectDetails<T extends ViewableWithIDAndImage>
    extends ConsumerStatefulWidget {
  static const snapPositions = <double>[0, 0.85, 1];
  static const snapDuration = Duration(milliseconds: 300);

  static ListArrangement getLastArrangementFor({
    required UserPreferencesService preferences,
    required QueryableType type,
    required List<OrderBy> Function() orElse,
    bool inServiceContext = false,
  }) {
    final key = OrderByPreferenceKey(
      type: type,
      inServiceContext: inServiceContext,
    );

    final savedOrderBy = preferences.getLastOrderByFor(key);
    final orderBy = savedOrderBy ?? orElse();
    if (savedOrderBy == null) {
      unawaited(preferences.setLastOrderByFor(key, orderBy));
    }

    return ListArrangement(
      orderBy: orderBy,
      secondLineField: preferences.getLastSecondLineFieldFor(key),
    );
  }

  static Future<void> saveLastArrangementFor({
    required UserPreferencesService preferences,
    required QueryableType type,
    required ListArrangement arrangement,
    bool inServiceContext = false,
  }) async {
    final key = OrderByPreferenceKey(
      type: type,
      inServiceContext: inServiceContext,
    );

    await preferences.setLastOrderByFor(key, arrangement.orderBy);
    await preferences.setLastSecondLineFieldFor(
      key,
      arrangement.secondLineField,
    );
  }

  final T? object;
  final String objectId;

  final Stream<T?> objectStream;

  final WidgetBuilder notFoundBuilder;
  final WidgetBuilderWithObject<T> editButtonBuilder;
  final List<Widget> Function(
    BuildContext context,
    T object,
    List<Widget> baseActions,
  )?
  appBarActionsBuilder;
  final WidgetBuilderWithObject<T> detailsBuilder;
  final SliverPersistentHeaderDelegate? sliverPersistentHeaderDelegate;
  final Map<Type, Widget Function(BuildContext)> tabsContentBuilders;
  final Widget Function(BuildContext, TabController, T)?
  floatingActionButtonBuilder;
  final Widget Function(BuildContext, TabController)? bottomNavBarBuilder;

  const ViewObjectDetails({
    required this.objectId,
    required this.objectStream,
    required this.notFoundBuilder,
    required this.editButtonBuilder,
    required this.detailsBuilder,
    this.tabsContentBuilders = const {},
    this.bottomNavBarBuilder,
    this.appBarActionsBuilder,
    this.sliverPersistentHeaderDelegate,
    this.floatingActionButtonBuilder,
    this.object,
    super.key,
  }) : assert(
         tabsContentBuilders.length == 0 ||
             sliverPersistentHeaderDelegate != null,
       );

  @override
  ConsumerState<ViewObjectDetails<T>> createState() =>
      _ViewObjectDetailsState<T>();
}

class _ViewObjectDetailsState<T extends ViewableWithIDAndImage>
    extends ConsumerState<ViewObjectDetails<T>> {
  late final ScrollController _scrollController = TrackingScrollController();
  late final double appBarMaxHeight = MediaQuery.sizeOf(context).width;
  Timer? _scrollTimer;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return StreamBuilder<T?>(
      initialData: widget.object,
      stream: widget.objectStream,
      builder: (context, snapshot) {
        if (snapshot.error case final error?) {
          return Scaffold(
            appBar: AppBar(
              backgroundColor: theme.scaffoldBackgroundColor,
            ),
            body: ErrorWidget.builder(
              FlutterErrorDetails(exception: error),
            ),
          );
        }

        final objectData = snapshot.data;
        if (objectData == null) {
          return Scaffold(
            appBar: AppBar(
              backgroundColor: theme.scaffoldBackgroundColor,
            ),
            body: snapshot.connectionState == ConnectionState.waiting
                ? const Center(child: CircularProgressIndicator())
                : widget.notFoundBuilder(context),
          );
        }

        final isObjectFullyLoaded =
            snapshot.connectionState == ConnectionState.active;

        final canEditObject =
            ref
                .read(authBlocProvider)
                .currentUserData
                ?.canEditObject(objectData) ??
            false;

        final baseAppBarActions = [
          if (!isObjectFullyLoaded)
            const Padding(
              padding: EdgeInsets.all(8),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (canEditObject)
            widget.editButtonBuilder(context, objectData),
        ];

        final slivers = [
          SliverAppBar(
            stretch: true,
            pinned: true,
            expandedHeight: appBarMaxHeight,
            actions:
                widget.appBarActionsBuilder?.call(
                  context,
                  objectData,
                  baseAppBarActions,
                ) ??
                baseAppBarActions,
            flexibleSpace: ViewableObjectAppBar(
              circleCrop: objectData is Person || objectData is User,
              viewable: switch (widget.object) {
                final object? when object.hasImage => object,
                _ => objectData,
              },
              appBarMaxHeight: appBarMaxHeight,
            ),
          ),
          widget.detailsBuilder(context, objectData),
          if (widget.sliverPersistentHeaderDelegate case final delegate?)
            SliverPersistentHeader(
              pinned: true,
              delegate: SelectionAwarePersistentHeaderDelegate(delegate),
            ),
        ];

        final body = widget.tabsContentBuilders.isEmpty
            ? CustomScrollView(
                controller: _scrollController,
                slivers: slivers,
              )
            : NestedScrollView(
                controller: _scrollController,
                headerSliverBuilder: (context, _) => [
                  SliverOverlapAbsorber(
                    handle: NestedScrollView.sliverOverlapAbsorberHandleFor(
                      context,
                    ),
                    sliver: MultiSliver(children: slivers),
                  ),
                ],
                body: TabBarView(
                  key: ValueKey(objectData.id),
                  children: widget.tabsContentBuilders.values
                      .mapIndexed(
                        (i, tabBuilder) =>
                            LazyTabPage(index: i, builder: tabBuilder),
                      )
                      .toList(),
                ),
              );

        final floatingActionButtonBuilder = widget.floatingActionButtonBuilder;
        final bottomNavBarBuilder = widget.bottomNavBarBuilder;
        final floatingActionButtonSitsInBottomBar =
            floatingActionButtonBuilder != null && bottomNavBarBuilder != null;
        final pageTheme = floatingActionButtonSitsInBottomBar
            ? theme.copyWith(
                floatingActionButtonTheme: theme.floatingActionButtonTheme
                    .copyWith(elevation: 0),
              )
            : theme;

        return ListSelectionHost(
          child: Theme(
            data: pageTheme,
            child: DefaultTabController(
              length: widget.tabsContentBuilders.length,
              child: Scaffold(
                body: NotificationListener<ScrollEndNotification>(
                  onNotification: _onScrollEnd,
                  child: body,
                ),
                bottomNavigationBar: bottomNavBarBuilder != null
                    ? Builder(
                        builder: (context) => BottomAppBar(
                          child: bottomNavBarBuilder(
                            context,
                            DefaultTabController.of(context),
                          ),
                        ),
                      )
                    : null,
                floatingActionButtonLocation: bottomNavBarBuilder != null
                    ? FloatingActionButtonLocation.endContained
                    : null,
                floatingActionButton:
                    floatingActionButtonBuilder != null && canEditObject
                    ? Builder(
                        builder: (context) {
                          if (!isObjectFullyLoaded) {
                            return const LoadingFloatingActionButton();
                          }

                          return floatingActionButtonBuilder(
                            context,
                            DefaultTabController.of(context),
                            objectData,
                          );
                        },
                      )
                    : null,
              ),
            ),
          ),
        );
      },
    );
  }

  bool _onScrollEnd(ScrollEndNotification _) {
    if (!_scrollController.hasClients) return false;

    _scrollTimer?.cancel();
    _scrollTimer = Timer(
      ViewObjectDetails.snapDuration,
      () {
        if (!_scrollController.hasClients ||
            _scrollController.position.isScrollingNotifier.value) {
          return;
        }

        final maxScroll = appBarMaxHeight - kToolbarHeight;
        final currentScroll = _scrollController.offset;
        final scrollPercent = currentScroll / maxScroll;

        final nearestSnap = ViewObjectDetails.snapPositions.reduce(
          (nearest, element) =>
              (element - scrollPercent).abs() < (nearest - scrollPercent).abs()
              ? element
              : nearest,
        );

        if (scrollPercent < 1 && scrollPercent != nearestSnap) {
          unawaited(
            Future.microtask(() async {
              if (!_scrollController.hasClients ||
                  scrollPercent == nearestSnap) {
                return;
              }

              await _scrollController.animateTo(
                nearestSnap * maxScroll,
                duration: ViewObjectDetails.snapDuration,
                curve: Curves.easeOutExpo,
              );
            }),
          );
        }
      },
    );

    return false;
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _scrollTimer?.cancel();
    super.dispose();
  }
}
