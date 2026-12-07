import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The servant's own notebook once his profile is known: one state of
/// [ServantNotebookScreen].
class ServantNotebookView extends StatelessWidget {
  final CoreProfile profile;
  final ProgramCatalog? program;
  final ValueChanged<ProgressSnapshot> onOpenProgress;

  const ServantNotebookView({
    required this.profile,
    required this.onOpenProgress,
    this.program,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ServantNotebookCubit>();

    return BlocConsumer<ServantNotebookCubit, ServantNotebookState>(
      listenWhen: (_, current) => current is ServantNotebookNotified,
      listener: (context, state) {
        if (state case ServantNotebookNotified(:final notice)) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(notice.message)));
        }
      },
      builder: (context, state) => switch (state) {
        ServantNotebookLoading() => const Center(
          key: ServantNotebookScreenKeys.loading,
          child: CircularProgressIndicator(),
        ),
        ServantNotebookFeatureDisabled() => const SizedBox.shrink(),
        ServantNotebookLoadFailed(:final error) =>
          CoreStatusView.retryableError(
            key: ServantNotebookScreenKeys.loadFailed,
            title: 'تعذر تحميل النوتة',
            message: error.userMessage,
            onRetry: () => unawaited(cubit.refresh()),
          ),
        final ServantNotebookLoaded loaded => ServantNotebookContent(
          profile: profile,
          state: loaded,
          levelName:
              program?.levels.nameForLevel(loaded.dayView.progress.level) ??
              'المستوى ${loaded.dayView.progress.level}',
          onRefresh: cubit.refresh,
          onOpenOwnRule: () => ServantOwnRuleRoute(
            profileId: profile.id,
            displayName: profile.displayName,
          ).push(context),
          onOpenMedals: (medals) => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => ServantMemberMedalsScreen(
                firstName: profile.displayName,
                medals: medals,
              ),
            ),
          ),
          onDaySelected: (day) =>
              unawaited(cubit.sendQueuedMarksThenLoadDay(day)),
          onMarkItem: (itemKey, value) =>
              unawaited(cubit.markItem(itemKey: itemKey, value: value)),
          onRecordCommunion: () =>
              unawaited(cubit.recordSacrament(SacramentKind.communion)),
          onRecordConfession: () =>
              unawaited(cubit.recordSacrament(SacramentKind.confession)),
          onOpenProgress: onOpenProgress,
        ),
      },
    );
  }
}
