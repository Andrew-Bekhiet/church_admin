// ignore_for_file: avoid-returning-widgets
import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sliver_tools/sliver_tools.dart';

export 'view_object_details/view_area.dart';
export 'view_object_details/view_class.dart';
export 'view_object_details/view_family.dart';
export 'view_object_details/view_group.dart';
export 'view_object_details/view_person.dart';
export 'view_object_details/view_service.dart';
export 'view_object_details/view_store.dart';
export 'view_object_details/view_street.dart';

typedef WidgetBuilderWithObject<T> = WBuilderWithObject<T, Widget>;

typedef WBuilderWithObject<T, W extends Widget> = W Function(
  BuildContext context,
  T object,
);

class ViewObjectDetails<T extends ViewableWithIDAndImage>
    extends StatefulWidget {
  static const snapPositions = <double>[0, 0.85, 1];
  static const snapDuration = Duration(milliseconds: 300);

  static ListArrangement getLastArrangementFor({
    required QueryableType type,
    required List<OrderBy> Function() orElse,
    bool inServiceContext = false,
  }) {
    final key = OrderByPreferenceKey(
      type: type,
      inServiceContext: inServiceContext,
    );

    final savedOrderBy = UserPreferencesService.I.getLastOrderByFor(key);
    final orderBy = savedOrderBy ?? orElse();
    if (savedOrderBy == null) {
      unawaited(UserPreferencesService.I.setLastOrderByFor(key, orderBy));
    }

    return ListArrangement(
      orderBy: orderBy,
      secondLineField: UserPreferencesService.I.getLastSecondLineFieldFor(key),
    );
  }

  static Future<void> saveLastArrangementFor({
    required QueryableType type,
    required ListArrangement arrangement,
    bool inServiceContext = false,
  }) async {
    final key = OrderByPreferenceKey(
      type: type,
      inServiceContext: inServiceContext,
    );

    await UserPreferencesService.I.setLastOrderByFor(key, arrangement.orderBy);
    await UserPreferencesService.I.setLastSecondLineFieldFor(
      key,
      arrangement.secondLineField,
    );
  }

  final T? object;
  final String objectId;

  final Stream<T?> objectStream;
  final List<Type> childrenTypes;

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
    this.childrenTypes = const [],
    this.tabsContentBuilders = const {},
    this.bottomNavBarBuilder,
    this.appBarActionsBuilder,
    this.sliverPersistentHeaderDelegate,
    this.floatingActionButtonBuilder,
    this.object,
    super.key,
  }) : assert(
         childrenTypes.length == 0 || sliverPersistentHeaderDelegate != null,
       ),
       assert(childrenTypes.length == tabsContentBuilders.length);

  @override
  State<ViewObjectDetails<T>> createState() => _ViewObjectDetailsState<T>();
}

class _ViewObjectDetailsState<T extends ViewableWithIDAndImage>
    extends State<ViewObjectDetails<T>> {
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

        final currentUserData =
            AuthBloc.I.currentUserData ??
            (throw StateError('Only a signed-in user views object details'));
        final canEditObject = currentUserData.canEditObject(objectData);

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

        final body = widget.childrenTypes.isEmpty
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
                  children: widget.childrenTypes
                      .mapIndexed(
                        (i, type) => LazyTabPage(
                          index: i,
                          builder:
                              widget.tabsContentBuilders[type] ??
                              (throw StateError('$type has no tab content')),
                        ),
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
              length: widget.childrenTypes.length,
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
