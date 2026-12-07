import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class ServantNotebookScreen extends StatefulWidget {
  const ServantNotebookScreen({super.key});

  @override
  State<ServantNotebookScreen> createState() => _ServantNotebookScreenState();
}

class _ServantNotebookScreenState extends State<ServantNotebookScreen> {
  late final ServantNotebookCubit _cubit = ServantNotebookCubit();

  bool _isSheetOpen = false;

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child:
          BlocBuilder<
            SpiritualNotebookBootstrapCubit,
            SpiritualNotebookBootstrapState
          >(
            builder: (context, bootstrap) => switch (bootstrap.profile) {
              null when bootstrap.isLoading => const Center(
                child: CircularProgressIndicator(),
              ),
              null => CoreStatusView.retryableError(
                title: 'تعذر تحميل النوتة',
                message: bootstrap.error?.userMessage,
                onRetry: () => unawaited(
                  context.read<SpiritualNotebookBootstrapCubit>().load(
                    force: true,
                  ),
                ),
              ),
              // A feature that is off is hidden, not shown as an error
              // (church-admin.md §A15).
              final profile
                  when !profile.hasFeature(
                    ServantNotebookCubit.notebookFeature,
                  ) =>
                const SizedBox.shrink(),
              final profile => ServantNotebookView(
                profile: profile,
                program: bootstrap.program,
                onOpenProgress: (progress) => unawaited(
                  _openProgress(context, progress, bootstrap.program),
                ),
              ),
            },
          ),
    );
  }

  Future<void> _openProgress(
    BuildContext context,
    ProgressSnapshot progress,
    ProgramCatalog? program,
  ) async {
    if (_isSheetOpen) return;
    _isSheetOpen = true;
    try {
      await ServantProgressSheet.show(
        context,
        progress: progress,
        levelName: program?.levels.nameForLevel(progress.level),
        streak: program?.streak,
      );
    } finally {
      _isSheetOpen = false;
    }
  }

  @override
  void dispose() {
    unawaited(_cubit.close());

    super.dispose();
  }
}

abstract final class ServantNotebookScreenKeys extends WidgetKeys {
  static const Key ownRuleButton = ValueKey(
    (ServantNotebookScreenKeys, #ownRuleButton),
  );
  static const Key medalsButton = ValueKey(
    (ServantNotebookScreenKeys, #medalsButton),
  );
  static const Key offlineQueueBanner = ValueKey(
    (ServantNotebookScreenKeys, #offlineQueueBanner),
  );
  static const Key communionButton = ValueKey(
    (ServantNotebookScreenKeys, #communionButton),
  );
  static const Key confessionButton = ValueKey(
    (ServantNotebookScreenKeys, #confessionButton),
  );
  static const Key streakStat = ValueKey(
    (ServantNotebookScreenKeys, #streakStat),
  );
  static const Key levelStat = ValueKey(
    (ServantNotebookScreenKeys, #levelStat),
  );
  static const Key treeStat = ValueKey(
    (ServantNotebookScreenKeys, #treeStat),
  );
  static const Key weekStrip = ValueKey(
    (ServantNotebookScreenKeys, #weekStrip),
  );
  static const Key loading = ValueKey((ServantNotebookScreenKeys, #loading));
  static const Key loadFailed = ValueKey(
    (ServantNotebookScreenKeys, #loadFailed),
  );

  static Key itemTileFor(String itemKey) =>
      ValueKey((ServantNotebookScreenKeys, #itemTileFor, itemKey));
}
