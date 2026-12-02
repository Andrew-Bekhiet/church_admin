import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:clock/clock.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class ServantNotebookScreen extends StatefulWidget {
  const ServantNotebookScreen({super.key});

  @override
  State<ServantNotebookScreen> createState() => _ServantNotebookScreenState();
}

class _ServantNotebookScreenState extends State<ServantNotebookScreen> {
  late final ServantNotebookCubit _cubit = ServantNotebookCubit(
    notebookApi: globalProviderContainer.read(coreNotebookApiProvider),
    offlineQueue: globalProviderContainer.read(offlineMarkQueueProvider),
  );

  String? _loadedProfileId;
  int? _lastStreakMilestone;
  String? _lastErrorMessage;
  bool _isSheetOpen = false;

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
                  title: 'تعذر تحميل النوتة',
                  message: bootstrap.errorMessage,
                  onRetry: _retryBootstrap,
                );
              }

              if (!profile.hasFeature('notebook')) {
                return const CoreStatusView(
                  icon: Symbols.auto_stories,
                  title: 'النوتة غير مفعّلة',
                  subtitle: 'ميزة النوتة الروحية مقفولة حالياً لحسابك.',
                );
              }

              return BlocConsumer<ServantNotebookCubit, ServantNotebookState>(
                listenWhen: (previous, current) =>
                    previous.dayView?.streakMilestone !=
                        current.dayView?.streakMilestone ||
                    previous.errorMessage != current.errorMessage,
                listener: (context, state) {
                  final milestone = state.dayView?.streakMilestone;
                  if (milestone != _lastStreakMilestone) {
                    _lastStreakMilestone = milestone;
                    if (milestone != null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'مبروك! وصلت لسلسلة $milestone يوم متواصل',
                          ),
                        ),
                      );
                    }
                  }

                  final error = state.errorMessage;
                  if (error != _lastErrorMessage) {
                    _lastErrorMessage = error;
                    if (error != null && state.dayView != null) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(error)));
                    }
                  }
                },
                builder: (context, state) => ServantNotebookContent(
                  profile: profile,
                  state: state,
                  onRefresh: () => _cubit.loadDay(profile.id),
                  onOpenOwnRule: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ServantOwnRuleScreen(
                          profileId: profile.id,
                          displayName: profile.displayName,
                        ),
                      ),
                    );
                  },
                  onOpenMedals: (medals) {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ServantChildMedalsScreen(
                          firstName: profile.displayName,
                          medals: medals,
                        ),
                      ),
                    );
                  },
                  onDaySelected: (day) =>
                      unawaited(_cubit.loadDay(profile.id, day: day)),
                  onMarkItem: (itemKey, value) => unawaited(
                    _cubit.markItem(
                      profileId: profile.id,
                      itemKey: itemKey,
                      value: value,
                    ),
                  ),
                  onRecordCommunion: () => unawaited(
                    _recordSacrament(
                      context,
                      profileId: profile.id,
                      kind: 'communion',
                      label: 'تم تسجيل التناول',
                    ),
                  ),
                  onRecordConfession: () => unawaited(
                    _recordSacrament(
                      context,
                      profileId: profile.id,
                      kind: 'confession',
                      label: 'تم تسجيل الاعتراف',
                    ),
                  ),
                  onOpenProgress: (progress) =>
                      unawaited(_openProgress(context, progress)),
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
    if (profile == null ||
        !profile.hasFeature('notebook') ||
        _loadedProfileId == profile.id) {
      return;
    }
    _loadedProfileId = profile.id;
    unawaited(_cubit.loadDay(profile.id));
  }

  Future<void> _openProgress(
    BuildContext context,
    ProgressSnapshot progress,
  ) async {
    if (_isSheetOpen) return;
    _isSheetOpen = true;
    try {
      await ServantProgressSheet.show(context, progress: progress);
    } finally {
      _isSheetOpen = false;
    }
  }

  Future<void> _recordSacrament(
    BuildContext context, {
    required String profileId,
    required String kind,
    required String label,
  }) async {
    final today = NotebookItemCatalog.formatIsoDay(clock.now());
    final error = await _cubit.recordSacrament(
      profileId: profileId,
      kind: kind,
      date: today,
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(error ?? label)));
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

  static Key itemTileFor(String itemKey) =>
      ValueKey((ServantNotebookScreenKeys, #itemTileFor, itemKey));
}
