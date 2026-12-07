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
            builder: (context, bootstrap) {
              final profile = bootstrap.profile;
              if (bootstrap.isLoading && profile == null) {
                return const Center(child: CircularProgressIndicator());
              }

              if (profile == null) {
                return CoreStatusView.retryableError(
                  title: 'تعذر تحميل النوتة',
                  message: bootstrap.errorMessage,
                  onRetry: _retryBootstrap,
                );
              }

              // A feature that is off is hidden, not shown as an error
              // (church-admin.md §A15).
              if (!profile.hasFeature(ServantNotebookCubit.notebookFeature)) {
                return const SizedBox.shrink();
              }

              final levels = bootstrap.program?.levels;

              return BlocConsumer<ServantNotebookCubit, ServantNotebookState>(
                listenWhen: (previous, current) =>
                    previous.notice != current.notice,
                listener: (context, state) {
                  if (state.notice case final notice?) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(notice.message)));
                  }
                },
                builder: (context, state) => ServantNotebookContent(
                  profile: profile,
                  state: state,
                  levelName: switch (state.dayView?.progress.level) {
                    final level? =>
                      levels?.nameForLevel(level) ?? 'المستوى $level',
                    null => null,
                  },
                  onRefresh: _cubit.refresh,
                  onOpenOwnRule: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ServantOwnRuleScreen(
                        profileId: profile.id,
                        displayName: profile.displayName,
                      ),
                    ),
                  ),
                  onOpenMedals: (medals) => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ServantMemberMedalsScreen(
                        firstName: profile.displayName,
                        medals: medals,
                      ),
                    ),
                  ),
                  onDaySelected: (day) =>
                      unawaited(_cubit.sendQueuedMarksThenLoadDay(day)),
                  onMarkItem: (itemKey, value) => unawaited(
                    _cubit.markItem(itemKey: itemKey, value: value),
                  ),
                  onRecordCommunion: () => unawaited(
                    _cubit.recordSacrament(SacramentKind.communion),
                  ),
                  onRecordConfession: () => unawaited(
                    _cubit.recordSacrament(SacramentKind.confession),
                  ),
                  onOpenProgress: (progress) => unawaited(
                    _openProgress(
                      context,
                      progress,
                      levelName: levels?.nameForLevel(progress.level),
                      streak: bootstrap.program?.streak,
                    ),
                  ),
                ),
              );
            },
          ),
    );
  }

  void _retryBootstrap() {
    unawaited(SpiritualNotebookBootstrapCubit.I.load(force: true));
  }

  Future<void> _openProgress(
    BuildContext context,
    ProgressSnapshot progress, {
    String? levelName,
    ProgramStreakDef? streak,
  }) async {
    if (_isSheetOpen) return;
    _isSheetOpen = true;
    try {
      await ServantProgressSheet.show(
        context,
        progress: progress,
        levelName: levelName,
        streak: streak,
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
  static const Key levelStat = ValueKey(
    (ServantNotebookScreenKeys, #levelStat),
  );

  static Key itemTileFor(String itemKey) =>
      ValueKey((ServantNotebookScreenKeys, #itemTileFor, itemKey));
}
