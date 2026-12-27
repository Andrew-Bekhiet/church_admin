import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_notebook_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_feature.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/program_catalog.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/progress_snapshot.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/core_session_gate.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_notebook_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/core_api_exception_user_message.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/notebook_skeleton_shape.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/program_levels_def_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/core_status_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/notebook_skeleton.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_notebook_app_bar.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_progress_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/rule_questions_access.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// «نوتتي»: the servant's own notebook, under [CoreSessionGate].
class ServantNotebookScreen extends ConsumerStatefulWidget {
  const ServantNotebookScreen({super.key});

  @override
  ConsumerState<ServantNotebookScreen> createState() =>
      _ServantNotebookScreenState();
}

class _ServantNotebookScreenState extends ConsumerState<ServantNotebookScreen> {
  late final ServantNotebookCubit _cubit = ServantNotebookCubit(
    notebookApi: ref.read(coreNotebookApiProvider),
    offlineQueue: ref.read(offlineMarkQueueProvider),
    bootstrap: ref.read(spiritualNotebookBootstrapCubitProvider),
    featureFlags: ref.read(featureFlagsRepoProvider),
    connectivity: ref.read(connectivityServiceProvider).connectivityStream,
  );

  bool _isSheetOpen = false;

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).notebookDay;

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
                  answersQuestions: bootstrap.hasRuleQuestionsWith(
                    ref.read(featureFlagsRepoProvider),
                  ),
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
                      title: texts.screen.loadFailed,
                      message: error.userMessage,
                      onRetry: () => unawaited(
                        context.read<SpiritualNotebookBootstrapCubit>().load(
                          force: true,
                        ),
                      ),
                    ),
                  // A notebook that is off is not an error: its ways in are
                  // hidden, so only a stale one lands here.
                  SpiritualNotebookBootstrapLoaded() => CoreStatusView(
                    key: ServantNotebookScreenKeys.notebookOff,
                    icon: Symbols.event_busy,
                    title: texts.screen.offTitle,
                    subtitle: texts.screen.offHint,
                  ),
                  SpiritualNotebookBootstrapInitial() ||
                  SpiritualNotebookBootstrapLoading() =>
                    const NotebookSkeleton.page(
                      key: ServantNotebookScreenKeys.loading,
                      shape: NotebookSkeletonShape.notebook,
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
        levelName: program?.levels.levelNameIn(
          Translations.of(context),
          progress.level,
        ),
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
  static const Key loading = ValueKey((ServantNotebookScreenKeys, #loading));
  static const Key loadFailed = ValueKey(
    (ServantNotebookScreenKeys, #loadFailed),
  );
  static const Key notebookOff = ValueKey(
    (ServantNotebookScreenKeys, #notebookOff),
  );
}
