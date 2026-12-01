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
  late final ServantAccountCubit _cubit = ServantAccountCubit(
    notebookApi: globalProviderContainer.read(coreNotebookApiProvider),
  );

  String? _loadedProfileId;

  @override
  void initState() {
    super.initState();
    _maybeLoadProfile(SpiritualNotebookBootstrapCubit.I.state.profile);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child:
          BlocConsumer<
            SpiritualNotebookBootstrapCubit,
            SpiritualNotebookBootstrapState
          >(
            listener: (context, bootstrap) {
              _maybeLoadProfile(bootstrap.profile);
            },
            builder: (context, bootstrap) {
              final profile = bootstrap.profile;
              if (bootstrap.isLoading && profile == null) {
                return const Center(child: CircularProgressIndicator());
              }

              if (profile == null) {
                return CoreStatusView.retryableError(
                  title: 'تعذر تحميل حسابك',
                  message: bootstrap.errorMessage,
                  onRetry: _retryBootstrap,
                );
              }

              return BlocConsumer<ServantAccountCubit, ServantAccountState>(
                listenWhen: (previous, current) =>
                    current.errorMessage != null &&
                    current.errorMessage != previous.errorMessage,
                listener: (context, state) {
                  final error = state.errorMessage;
                  if (error != null) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(error)));
                  }
                },
                builder: (context, state) => ServantAccountContent(
                  profile: profile,
                  state: state,
                  onRefresh: () => _cubit.load(profile.id),
                  onGenerateClaimCode: () =>
                      unawaited(_cubit.generateClaimCode(profile.id)),
                  onInboxItemTap: (item) =>
                      unawaited(_cubit.markInboxRead(profile.id, item)),
                  onLoadMoreInbox: () =>
                      unawaited(_cubit.loadMoreInbox(profile.id)),
                  onTogglePref: (pref, enabled) =>
                      unawaited(_cubit.togglePref(profile.id, pref, enabled)),
                  onToggleItemReminder: (reminder, enabled) => unawaited(
                    _cubit.toggleItemReminder(profile.id, reminder, enabled),
                  ),
                  onOpenAdminFeatures: () => Navigator.of(context).push<void>(
                    MaterialPageRoute<void>(
                      builder: (_) => const ServantAdminFeaturesScreen(),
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

  void _maybeLoadProfile(CoreProfile? profile) {
    if (profile == null || _loadedProfileId == profile.id) return;
    _loadedProfileId = profile.id;
    unawaited(_cubit.load(profile.id));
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
  static const Key adminFeaturesButton = ValueKey(
    (ServantAccountScreenKeys, #adminFeaturesButton),
  );
}
