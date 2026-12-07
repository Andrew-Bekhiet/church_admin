import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class ServantAccountScreen extends StatefulWidget {
  const ServantAccountScreen({super.key});

  @override
  State<ServantAccountScreen> createState() => _ServantAccountScreenState();
}

class _ServantAccountScreenState extends State<ServantAccountScreen> {
  late final ServantAccountCubit _cubit = ServantAccountCubit();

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
                  title: 'تعذر تحميل حسابك',
                  message: bootstrap.error?.userMessage,
                  onRetry: _retryBootstrap,
                );
              }

              return BlocConsumer<ServantAccountCubit, ServantAccountState>(
                listenWhen: (previous, current) =>
                    previous.notice != current.notice,
                listener: (context, state) {
                  if (state.notice case final notice?) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(notice.message)));
                  }
                },
                builder: (context, state) => ServantAccountContent(
                  profile: profile,
                  state: state,
                  onRefresh: _cubit.load,
                  onGenerateClaimCode: () =>
                      unawaited(_cubit.generateClaimCode()),
                  onInboxItemTap: (item) =>
                      unawaited(_cubit.markInboxRead(item)),
                  onLoadMoreInbox: () => unawaited(_cubit.loadMoreInbox()),
                  onTogglePref: (pref, enabled) =>
                      unawaited(_cubit.togglePref(pref, enabled)),
                  onToggleItemReminder: (reminder, enabled) => unawaited(
                    _cubit.toggleItemReminder(reminder, enabled),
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

  @override
  void dispose() {
    unawaited(_cubit.close());

    super.dispose();
  }
}

abstract final class ServantAccountScreenKeys extends WidgetKeys {
  static const Key generateClaimCodeButton = ValueKey(
    (ServantAccountScreenKeys, #generateClaimCodeButton),
  );
  static const Key claimCodeDisplay = ValueKey(
    (ServantAccountScreenKeys, #claimCodeDisplay),
  );
  static const Key copyClaimCodeButton = ValueKey(
    (ServantAccountScreenKeys, #copyClaimCodeButton),
  );
  static const Key claimCodeExpiry = ValueKey(
    (ServantAccountScreenKeys, #claimCodeExpiry),
  );
  static const Key newClaimCodeButton = ValueKey(
    (ServantAccountScreenKeys, #newClaimCodeButton),
  );
  static const Key followersSection = ValueKey(
    (ServantAccountScreenKeys, #followersSection),
  );
  static const Key inboxSection = ValueKey(
    (ServantAccountScreenKeys, #inboxSection),
  );
  static const Key loadMoreInboxButton = ValueKey(
    (ServantAccountScreenKeys, #loadMoreInboxButton),
  );
  static const Key prefsSection = ValueKey(
    (ServantAccountScreenKeys, #prefsSection),
  );
  static const Key itemRemindersSection = ValueKey(
    (ServantAccountScreenKeys, #itemRemindersSection),
  );

  static Key followerFor(int index) =>
      ValueKey((ServantAccountScreenKeys, #followerFor, index));

  static Key prefFor(String kind) =>
      ValueKey((ServantAccountScreenKeys, #prefFor, kind));

  static Key itemReminderFor(String itemKey) =>
      ValueKey((ServantAccountScreenKeys, #itemReminderFor, itemKey));
}
