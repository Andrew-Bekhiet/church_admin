import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// «نوتتي»: the servant's own notebook, under [CoreSessionGate].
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
            builder: (context, bootstrap) => switch (bootstrap) {
              SpiritualNotebookBootstrapLoaded(:final profile?)
                  when profile.hasFeature(CoreFeature.notebook) =>
                ServantNotebookView(
                  profile: profile,
                  program: bootstrap.program,
                  isBeta: _cubit.isBeta,
                  onOpenProgress: (progress) => unawaited(
                    _openProgress(context, progress, bootstrap.program),
                  ),
                ),
              _ => Scaffold(
                appBar: ServantNotebookAppBar(isBeta: _cubit.isBeta),
                body: switch (bootstrap) {
                  SpiritualNotebookBootstrapFailed(:final error) =>
                    CoreStatusView.retryableError(
                      key: ServantNotebookScreenKeys.loadFailed,
                      title: 'تعذر تحميل النوتة',
                      message: error.userMessage,
                      onRetry: () => unawaited(
                        context.read<SpiritualNotebookBootstrapCubit>().load(
                          force: true,
                        ),
                      ),
                    ),
                  // A notebook that is off is not an error: its ways in are
                  // hidden, so only a stale one lands here.
                  SpiritualNotebookBootstrapLoaded() => const CoreStatusView(
                    key: ServantNotebookScreenKeys.notebookOff,
                    icon: Symbols.event_busy,
                    title: 'النوتة مش متاحة لحسابك دلوقتي',
                    subtitle: 'أول ما تتفتح لحسابك هتلاقيها هنا.',
                  ),
                  SpiritualNotebookBootstrapInitial() ||
                  SpiritualNotebookBootstrapLoading() => const Center(
                    key: ServantNotebookScreenKeys.loading,
                    child: CircularProgressIndicator(),
                  ),
                },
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
        treeStages: program?.treeStages ?? const [],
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
  static const Key offlineQueueBanner = ValueKey(
    (ServantNotebookScreenKeys, #offlineQueueBanner),
  );
  static const Key weekStrip = ValueKey(
    (ServantNotebookScreenKeys, #weekStrip),
  );
  static const Key loading = ValueKey((ServantNotebookScreenKeys, #loading));
  static const Key loadFailed = ValueKey(
    (ServantNotebookScreenKeys, #loadFailed),
  );
  static const Key notebookOff = ValueKey(
    (ServantNotebookScreenKeys, #notebookOff),
  );
}
