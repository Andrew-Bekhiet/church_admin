import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:khen_efi_tree/khen_efi_tree.dart';
import 'package:material_ui/material_ui.dart';

/// «نوتتي النهارده» on the home: the servant's tree, his streak and today's
/// water, for a servant whose Core profile has the notebook. Nothing shows
/// until today has loaded, or when it cannot load.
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
  // send the same mark twice. While it loads or fails, the card stays hidden.
  late final ServantNotebookCubit _notebook = ServantNotebookCubit();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<
      SpiritualNotebookBootstrapCubit,
      SpiritualNotebookBootstrapState
    >(
      buildWhen: (previous, current) =>
          previous.offersNotebook != current.offersNotebook ||
          previous.program != current.program,
      builder: (context, bootstrap) =>
          BlocBuilder<ServantNotebookCubit, ServantNotebookState>(
            bloc: _notebook,
            builder: (context, notebook) {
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

  /// Opens «نوتتي», then shows today again: the servant may have marked it
  /// there.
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
