import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/domain/entity/viewable.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/providers/message_providers.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/bulk_actions/application/bulk_action_invocation_cubit.dart';
import 'package:church_admin/src/features/bulk_actions/application/bulk_action_invocation_state.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/bulk_action.dart';
import 'package:church_admin/src/features/entity_kit/application/list_selection/list_selection_cubit.dart';
import 'package:church_admin/src/features/entity_kit/application/list_selection/list_selection_state.dart';
import 'package:church_admin/src/features/entity_kit/application/viewable_object_list_controller.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/select_all_or_none_button.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class ListSelectionBar extends ConsumerWidget implements PreferredSizeWidget {
  final ViewableObjectListController list;
  final double toolbarHeight;

  @override
  Size get preferredSize => Size.fromHeight(toolbarHeight);

  const ListSelectionBar({
    required this.list,
    this.toolbarHeight = kToolbarHeight,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final onBarColor = theme.colorScheme.onPrimaryContainer;
    final selection = context.read<ListSelectionCubit>();

    return BlocProvider(
      create: (_) => BulkActionInvocationCubit(
        analyticsService: AnalyticsService.I,
        loggingService: LoggingService.I,
      ),
      child: BlocBuilder<ListSelectionCubit, ListSelectionState>(
        builder: (context, state) => switch (state) {
          ListSelectionInactive() => const SizedBox.shrink(),
          final ListSelectionActive state => AppBar(
            key: ListSelectionBarKeys.bar,
            toolbarHeight: toolbarHeight,
            backgroundColor: theme.colorScheme.primaryContainer,
            foregroundColor: onBarColor,
            titleTextStyle: theme.textTheme.titleLarge?.copyWith(
              color: onBarColor,
            ),
            leading: IconButton(
              key: ListSelectionBarKeys.closeButton,
              tooltip: Translations.of(context)
                  .bulkActions
                  .selectionBar
                  .clearSelectionTooltip,
              icon: const Icon(Symbols.close),
              onPressed: selection.endUnlessAlwaysActive,
            ),
            title: Text(
              Translations.of(context).bulkActions
                  .selectedCount(count: state.selected.length),
              key: ListSelectionBarKeys.selectedCount,
            ),
            actions: [
              StreamBuilder<List<Viewable>>(
                initialData: list.currentFilteredObjectsOrNull,
                stream: list.filteredObjectsStream,
                builder: (_, shownItemsSnapshot) {
                  final shownItems =
                      shownItemsSnapshot.data ?? const <Viewable>[];

                  return SelectAllOrNoneButton(
                    key: ListSelectionBarKeys.selectAllButton,
                    areAllShownItemsSelected: state.areAllSelected(shownItems),
                    onSelectAll: () => selection.selectAll(shownItems),
                    onSelectNone: () => selection.deselectAll(shownItems),
                  );
                },
              ),
              BlocBuilder<BulkActionInvocationCubit, BulkActionInvocationState>(
                builder: (context, invocation) => Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final action
                        in ref
                            .read(bulkActionsRegistryProvider)
                            .actionsApplicableToAnyOf(
                              state.selected,
                            ))
                      IconButton(
                        key: ListSelectionBarKeys.actionButtonFor(action),
                        tooltip: action.label,
                        icon: action.icon,
                        onPressed: invocation is BulkActionRunning
                            ? null
                            : () => _invoke(context, action, state),
                      ),
                  ],
                ),
              ),
            ],
          ),
        },
      ),
    );
  }

  void _invoke(
    BuildContext context,
    BulkAction<Object?> action,
    ListSelectionActive state,
  ) {
    final applicableItems = action.filterApplicableItems(
      state.inOrderOf(list.currentFilteredObjectsOrNull ?? const []).selected,
    );

    unawaited(
      context.read<BulkActionInvocationCubit>().invoke(
        actionKey: action.key,
        items: applicableItems,
        run: () => action.run(context, applicableItems),
      ),
    );
  }
}

abstract final class ListSelectionBarKeys extends WidgetKeys {
  static const Key bar = ValueKey((ListSelectionBarKeys, #bar));
  static const Key closeButton = ValueKey((ListSelectionBarKeys, #closeButton));
  static const Key selectAllButton = ValueKey((
    ListSelectionBarKeys,
    #selectAllButton,
  ));
  static const Key selectedCount = ValueKey((
    ListSelectionBarKeys,
    #selectedCount,
  ));

  static Key actionButtonFor(BulkAction<Object?> action) =>
      ValueKey((ListSelectionBarKeys, #actionButtonFor, action.key));
}
