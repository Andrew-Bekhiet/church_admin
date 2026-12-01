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
              if (profile == null) {
                return const Center(child: CircularProgressIndicator());
              }

              return BlocBuilder<ServantAccountCubit, ServantAccountState>(
                builder: (context, state) => ServantAccountContent(
                  profile: profile,
                  state: state,
                  onRefresh: () => _cubit.load(profile.id),
                  onGenerateClaimCode: () =>
                      unawaited(_cubit.generateClaimCode(profile.id)),
                  onInboxItemTap: (item) =>
                      unawaited(_cubit.markInboxRead(profile.id, item)),
                  onTogglePref: (pref, enabled) =>
                      unawaited(_cubit.togglePref(profile.id, pref, enabled)),
                ),
              );
            },
          ),
    );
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
  static const Key prefsSection = ValueKey(
    (ServantAccountScreenKeys, #prefsSection),
  );
}
