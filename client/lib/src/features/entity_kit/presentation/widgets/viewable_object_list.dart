import 'dart:async';

import 'package:church_admin/src/core/domain/entity/viewable.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/application/list_selection/list_selection_cubit.dart';
import 'package:church_admin/src/features/entity_kit/application/list_selection/list_selection_state.dart';
import 'package:church_admin/src/features/entity_kit/application/viewable_object_list_controller.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/viewable_object_list_type.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/viewable_object_widget_config.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/list_selection_host.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_list_indexed_item.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class ViewableObjectList<T extends Viewable> extends StatefulWidget {
  final ScrollController? scrollController;
  final SliverOverlapAbsorberHandle? nestedScrollOverlapHandle;
  final ViewableObjectListController<T> objectsController;
  final ListSelectionCubit? selection;
  final ItemBuilder<T>? itemBuilder;
  final ViewableObjectWidgetConfig<T>? viewableObjectWidgetConfig;
  final bool itemsExpandable;
  final bool addSeparator;
  final ViewableObjectListType type;

  const ViewableObjectList({
    required this.objectsController,
    this.type = ViewableObjectListType.list,
    this.itemsExpandable = false,
    this.addSeparator = true,
    this.selection,
    this.itemBuilder,
    this.viewableObjectWidgetConfig,
    this.scrollController,
    this.nestedScrollOverlapHandle,
    super.key,
  });

  @override
  State<ViewableObjectList> createState() => _ViewableObjectListState<T>();
}

class _ViewableObjectListState<T extends Viewable>
    extends State<ViewableObjectList<T>> {
  static const _loadNextPageThreshold = 0.9;
  static const _viewportMiddleFraction = 0.5;

  ViewableObjectListController<T> get objectsController =>
      widget.objectsController;

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).entityKit;
    final list = NotificationListener<ScrollNotification>(
      onNotification: _maybePaginateForward,
      child: StreamBuilder<List<T>>(
        initialData: objectsController.currentFilteredObjectsOrNull,
        stream: objectsController.filteredObjectsStream,
        builder: (_, snapshot) {
          if (snapshot.error case final error?) {
            return ErrorWidget.builder(
              FlutterErrorDetails(exception: error),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final items = snapshot.requireData;

          if (items.isEmpty && !objectsController.isLoading) {
            return Center(
              child: Text(
                texts.viewableObjectList.empty,
                key: ViewableObjectListKeys.emptyMessage,
              ),
            );
          } else if (items.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          return CustomScrollView(
            scrollCacheExtent: const ScrollCacheExtent.pixels(250),
            controller: widget.scrollController,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              if (widget.nestedScrollOverlapHandle case final handle?)
                SliverOverlapInjector(handle: handle),
              SliverPadding(
                padding: const EdgeInsets.all(2),
                sliver: switch (widget.type) {
                  ViewableObjectListType.grid ||
                  ViewableObjectListType.grid3 => SliverGrid.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: widget.type.columns,
                      crossAxisSpacing: 4,
                      mainAxisSpacing: 4,
                    ),
                    itemBuilder: (_, i) => ViewableObjectListIndexedItem(
                      index: i,
                      items: items,
                      list: widget,
                    ),
                    itemCount: items.length + (items.length % 2) + 2,
                  ),

                  ViewableObjectListType.list when widget.itemsExpandable =>
                    SliverList.builder(
                      itemBuilder: (_, i) => ViewableObjectListIndexedItem(
                        index: i,
                        items: items,
                        list: widget,
                      ),
                      itemCount: items.length + 2,
                    ),

                  ViewableObjectListType.list =>
                    SliverPrototypeExtentList.builder(
                      prototypeItem: HeroMode(
                        enabled: false,
                        child: ViewableObjectListIndexedItem(
                          index: 0,
                          items: items,
                          list: widget,
                        ),
                      ),
                      itemBuilder: (_, i) => ViewableObjectListIndexedItem(
                        index: i,
                        items: items,
                        list: widget,
                      ),
                      itemCount: items.length + 2,
                    ),
                },
              ),
            ],
          );
        },
      ),
    );

    final listRegisteringWithHost =
        BlocListener<ListSelectionCubit, ListSelectionState>(
          listenWhen: (previous, current) =>
              previous is ListSelectionInactive &&
              current is ListSelectionActive,
          listener: (context, _) => ListSelectionHost.maybeOf(
            context,
          )?.register(context.read(), list: objectsController),
          child: list,
        );

    return switch (widget.selection) {
      final selection? => BlocProvider.value(
        value: selection,
        child: listRegisteringWithHost,
      ),
      null => BlocProvider(
        create: (_) => ListSelectionCubit(),
        child: listRegisteringWithHost,
      ),
    };
  }

  bool _maybePaginateForward(ScrollNotification notification) {
    final metrics = notification.metrics;

    final middleItemScrollExtent =
        metrics.pixels + metrics.viewportDimension * _viewportMiddleFraction;
    final middleItemScrollFraction =
        (middleItemScrollExtent / metrics.extentTotal).clamp(
          0.0,
          1.0,
        );

    final isNearOrAtBottomEdge =
        metrics.pixels > metrics.minScrollExtent &&
        (metrics.atEdge ||
            metrics.outOfRange ||
            middleItemScrollFraction >= _loadNextPageThreshold);

    final shouldLoadNextPage =
        notification is ScrollEndNotification &&
        isNearOrAtBottomEdge &&
        objectsController.hasMore;

    if (shouldLoadNextPage) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => unawaited(objectsController.listenToNextPage()),
      );

      return false;
    }

    final totalItemsCount =
        objectsController.currentFilteredObjectsOrNull?.length;
    if (totalItemsCount == null || totalItemsCount == 0) return false;

    final middleVisibleItemIndex =
        (middleItemScrollFraction * totalItemsCount).floor() - 1;
    unawaited(
      objectsController.itemVisibleAt(
        middleVisibleItemIndex.clamp(0, totalItemsCount - 1),
      ),
    );

    return false;
  }
}

typedef ItemBuilder<T extends Viewable> = Widget Function(
  BuildContext context,
  T item,
  ViewableObjectWidgetConfig<T>? config,
);

abstract final class ViewableObjectListKeys extends WidgetKeys {
  static const Key emptyMessage = ValueKey((
    ViewableObjectListKeys,
    #emptyMessage,
  ));
}
