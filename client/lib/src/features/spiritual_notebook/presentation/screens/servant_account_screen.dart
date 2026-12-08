import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// «حسابي»: the servant's inbox, reminders, notification preferences,
/// followers and claim code, under [CoreSessionGate].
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
      child: Scaffold(
        appBar: AppBar(title: const Text('حسابي')),
        body:
            BlocBuilder<
              SpiritualNotebookBootstrapCubit,
              SpiritualNotebookBootstrapState
            >(
              builder: (context, bootstrap) => switch (bootstrap.profile) {
                null when bootstrap.isLoading => const Center(
                  child: CircularProgressIndicator(),
                ),
                null => CoreStatusView.retryableError(
                  title: 'تعذر تحميل حسابك',
                  message: bootstrap.error?.userMessage,
                  onRetry: () => unawaited(
                    context.read<SpiritualNotebookBootstrapCubit>().load(
                      force: true,
                    ),
                  ),
                ),
                final profile => ServantAccountView(profile: profile),
              },
            ),
      ),
    );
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

  static const Key loading = ValueKey((ServantAccountScreenKeys, #loading));
  static const Key loadFailed = ValueKey(
    (ServantAccountScreenKeys, #loadFailed),
  );

  static Key followerFor(int index) =>
      ValueKey((ServantAccountScreenKeys, #followerFor, index));

  static Key followerDetailsFor(int index) =>
      ValueKey((ServantAccountScreenKeys, #followerDetailsFor, index));

  static Key inboxItemFor(String id) =>
      ValueKey((ServantAccountScreenKeys, #inboxItemFor, id));

  static Key prefTitleFor(String kind) =>
      ValueKey((ServantAccountScreenKeys, #prefTitleFor, kind));

  static Key prefFor(String kind) =>
      ValueKey((ServantAccountScreenKeys, #prefFor, kind));

  static Key itemReminderFor(String itemKey) =>
      ValueKey((ServantAccountScreenKeys, #itemReminderFor, itemKey));
}
