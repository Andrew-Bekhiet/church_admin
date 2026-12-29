import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The servant's account once his profile is known: one state of
/// [ServantAccountScreen].
class ServantAccountView extends StatelessWidget {
  final CoreProfile profile;

  const ServantAccountView({required this.profile, super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ServantAccountCubit>();

    return BlocConsumer<ServantAccountCubit, ServantAccountState>(
      listenWhen: (_, current) => current is ServantAccountNotified,
      listener: (context, state) {
        if (state case ServantAccountNotified(:final notice)) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(notice.message)));
        }
      },
      builder: (context, state) => switch (state) {
        ServantAccountLoading() => const NotebookSkeleton.page(
          key: ServantAccountScreenKeys.loading,
          shape: NotebookSkeletonShape.cards,
        ),
        ServantAccountLoadFailed(:final error) => CoreStatusView.retryableError(
          key: ServantAccountScreenKeys.loadFailed,
          title: 'تعذر تحميل حسابك',
          message: error.userMessage,
          onRetry: () => unawaited(cubit.load()),
        ),
        final ServantAccountLoaded loaded => ServantAccountContent(
          profile: profile,
          showsWhoReadsAnswers: profile.hasRuleQuestions,
          state: loaded,
          onRefresh: cubit.load,
          onGenerateClaimCode: () => unawaited(cubit.generateClaimCode()),
          onInboxItemTap: (item) => unawaited(cubit.markInboxRead(item)),
          onLoadMoreInbox: () => unawaited(cubit.loadMoreInbox()),
          onSetPrefEnabled: (pref, enabled) =>
              unawaited(cubit.setPrefEnabled(pref, enabled)),
          onSetItemReminderEnabled: (reminder, enabled) =>
              unawaited(cubit.setItemReminderEnabled(reminder, enabled)),
        ),
      },
    );
  }
}
