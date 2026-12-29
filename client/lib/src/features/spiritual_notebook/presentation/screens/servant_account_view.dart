import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/pending_actions_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_account_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_account_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_account_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/core_api_exception_user_message.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/notebook_skeleton_shape.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/servant_notice_message.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/core_status_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/notebook_skeleton.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_account_content.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/rule_questions_access.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The servant's account once his profile is known: one state of
/// [ServantAccountScreen].
class ServantAccountView extends ConsumerStatefulWidget {
  final CoreProfile profile;

  const ServantAccountView({required this.profile, super.key});

  @override
  ConsumerState<ServantAccountView> createState() => _ServantAccountViewState();
}

class _ServantAccountViewState extends ConsumerState<ServantAccountView> {
  final _pending = PendingActionsCubit();

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).notebookAccount;
    final profile = widget.profile;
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
      builder: (_, state) => switch (state) {
        ServantAccountLoading() => const NotebookSkeleton.page(
          key: ServantAccountScreenKeys.loading,
          shape: NotebookSkeletonShape.cards,
        ),
        ServantAccountLoadFailed(:final error) => CoreStatusView.retryableError(
          key: ServantAccountScreenKeys.loadFailed,
          title: texts.loadFailed,
          message: error.userMessage,
          onRetry: () => unawaited(cubit.load()),
        ),
        final ServantAccountLoaded loaded =>
          BlocBuilder<PendingActionsCubit, Set<Object>>(
            bloc: _pending,
            builder: (_, pending) => ServantAccountContent(
              profile: profile,
              showsWhoReadsAnswers: profile.hasRuleQuestionsWith(
                ref.read(featureFlagsRepoProvider),
              ),
              state: loaded,
              readingInboxIds: {
                for (final action in pending)
                  if (action case (#inbox, final String id)) id,
              },
              savingPrefKinds: {
                for (final action in pending)
                  if (action case (#pref, final String kind)) kind,
              },
              savingReminderKeys: {
                for (final action in pending)
                  if (action case (#reminder, final String key)) key,
              },
              onRefresh: cubit.load,
              onGenerateClaimCode: () => unawaited(cubit.generateClaimCode()),
              onInboxItemTap: (item) {
                if (item.isRead) return;
                unawaited(
                  _pending.run((
                    #inbox,
                    item.id,
                  ), () => cubit.markInboxRead(item)),
                );
              },
              onLoadMoreInbox: () => unawaited(cubit.loadMoreInbox()),
              onSetPrefEnabled: (pref, enabled) => unawaited(
                _pending.run((
                  #pref,
                  pref.kind,
                ), () => cubit.setPrefEnabled(pref, enabled)),
              ),
              onSetItemReminderEnabled: (reminder, enabled) => unawaited(
                _pending.run((
                  #reminder,
                  reminder.key,
                ), () => cubit.setItemReminderEnabled(reminder, enabled)),
              ),
            ),
          ),
      },
    );
  }

  @override
  void dispose() {
    unawaited(_pending.close());

    super.dispose();
  }
}
