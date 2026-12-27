import 'dart:async';

import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/repos/feature_flags_repository.dart';
import 'package:church_admin/src/core/services/connectivity_service.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_notebook_today_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_notebook_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_notebook_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/notebook_item_catalog.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/servant_water_drop.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/tree_thirst_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/core_session_gate.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/core_tree_mapping.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/notebook_skeleton_shape.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/notebook_skeleton.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/spiritual_notebook_tag.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/notebook_entry_visibility.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:khen_efi_tree/khen_efi_tree.dart';
import 'package:material_ui/material_ui.dart';

/// «نوتتي النهارده» on the home: the servant's tree, his streak and today's
/// water, for a servant whose Core profile has the notebook. The card's shape
/// holds its place while today loads; nothing shows when it cannot load.
///
/// Goes under [CoreSessionGate.quiet], which provides the bootstrap.
class HomeNotebookTodaySection extends StatefulWidget {
  const HomeNotebookTodaySection({super.key});

  @override
  State<HomeNotebookTodaySection> createState() =>
      _HomeNotebookTodaySectionState();
}

class _HomeNotebookTodaySectionState extends State<HomeNotebookTodaySection> {
  // A second cubit beside the notebook screen's is safe: marks queued offline
  // are sent one at a time by the shared OfflineMarkQueue, so the two never
  // send the same mark twice.
  late final ServantNotebookCubit _notebook = ServantNotebookCubit(
    notebookApi: globalProviderContainer.read(coreNotebookApiProvider),
    offlineQueue: globalProviderContainer.read(offlineMarkQueueProvider),
    bootstrap: SpiritualNotebookBootstrapCubit.I,
    featureFlags: FeatureFlagsRepository.I,
    connectivity: ConnectivityService.I.connectivityStream,
  );

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<
      SpiritualNotebookBootstrapCubit,
      SpiritualNotebookBootstrapState
    >(
      buildWhen: (previous, current) =>
          previous.offersNotebook != current.offersNotebook ||
          previous.program != current.program,
      builder: (_, bootstrap) =>
          BlocBuilder<ServantNotebookCubit, ServantNotebookState>(
            bloc: _notebook,
            builder: (context, notebook) {
              if (bootstrap.offersNotebook &&
                  notebook is ServantNotebookLoading) {
                // As far from its neighbours as the card is.
                return const Padding(
                  padding: EdgeInsetsDirectional.all(4),
                  child: NotebookSkeleton(
                    key: HomeNotebookTodaySectionKeys.loading,
                    shape: NotebookSkeletonShape.today,
                  ),
                );
              }
              if (notebook is! ServantNotebookLoaded ||
                  !bootstrap.offersNotebook) {
                return const SizedBox.shrink();
              }

              final dayView = notebook.dayView;
              final tree = dayView.progress.tree;
              final thirst = tree.thirst.state;

              return HomeNotebookTodayCard(
                tree: LivingTree.fromInput(
                  input: CoreTreeMapping(
                    stages: bootstrap.program?.treeStages ?? const [],
                  ).inputOf(tree),
                  frame: TreeFrame.card,
                  labels: false,
                ),
                treeStatus: [
                  NotebookItemCatalog.treeShapeLabel(tree.shape),
                  if (thirst != TreeThirstState.none) thirst.arabicLabel,
                ].join(' · '),
                streak: dayView.progress.streak,
                water: [
                  for (final item in dayView.waterItems)
                    ServantWaterDrop(
                      label: NotebookItemCatalog.shortLabelFor(item.key),
                      done: item.isCompleted,
                    ),
                ],
                tag: _notebook.isBeta
                    ? const SpiritualNotebookTag.beta()
                    : null,
                onOpen: () => unawaited(_openNotebook(context)),
              );
            },
          ),
    );
  }

  // Opens «نوتتي», then shows today again: the servant may have marked it
  // there.
  Future<void> _openNotebook(BuildContext context) async {
    await const ServantNotebookRoute().pushForResult<void>(context);
    if (!mounted) return;

    await _notebook.sendQueuedMarksThenLoadDay(CairoDay.today().wire);
  }

  @override
  void dispose() {
    unawaited(_notebook.close());

    super.dispose();
  }
}

abstract final class HomeNotebookTodaySectionKeys extends WidgetKeys {
  static const Key loading = ValueKey(
    (HomeNotebookTodaySectionKeys, #loading),
  );
}
