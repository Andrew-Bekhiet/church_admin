import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// A cohort member's rule, «القانون». Only a servant with `set_rule` on
/// [cohort] sees the editor.
class ServantMemberRuleScreen extends StatefulWidget {
  final ResolvedPersonInfo person;
  final CoreCohort cohort;

  /// He has not activated the app, so his level is set here.
  final bool isUnlinked;

  const ServantMemberRuleScreen({
    required this.person,
    required this.cohort,
    this.isUnlinked = false,
    super.key,
  });

  @override
  State<ServantMemberRuleScreen> createState() =>
      _ServantMemberRuleScreenState();
}

class _ServantMemberRuleScreenState extends State<ServantMemberRuleScreen> {
  late final ServantMemberRuleCubit _cubit = ServantMemberRuleCubit(
    personRef: widget.person.personRef,
    cohort: widget.cohort,
  );

  @override
  void initState() {
    super.initState();
    unawaited(_cubit.loadRule());
  }

  @override
  Widget build(BuildContext context) {
    final switchDuration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : Durations.medium2;

    return BlocProvider.value(
      value: _cubit,
      child: BlocConsumer<ServantMemberRuleCubit, ServantMemberRuleState>(
        listener: _reportOutcome,
        builder: (context, state) => UnsavedChangesGuard(
          hasUnsavedChanges:
              state is ServantMemberRuleLoaded && state.hasUnsavedChanges,
          isSaving: state is ServantMemberRuleSaving,
          child: Scaffold(
            appBar: AppBar(
              title: Text('قانون ${widget.person.firstName}'),
              actions: [
                if (state case final ServantMemberRuleLoaded loaded
                    when widget.isUnlinked && loaded.canSetRule)
                  IconButton(
                    key: ServantMemberRuleScreenKeys.levelButton,
                    tooltip: 'تعديل المستوى',
                    icon: loaded is ServantMemberRuleLevelSaving
                        ? const SizedBox.square(
                            dimension: 24,
                            child: CircularProgressIndicator(
                              key: ServantMemberRuleScreenKeys.savingLevel,
                              semanticsLabel: 'جاري حفظ المستوى',
                            ),
                          )
                        : const Icon(Symbols.stairs),
                    onPressed: loaded is ServantMemberRuleWriting
                        ? null
                        : () => unawaited(_openLevelDialog(loaded)),
                  ),
              ],
            ),
            bottomNavigationBar: switch (state) {
              final ServantMemberRuleLoaded loaded when loaded.canSetRule =>
                RuleSaveBar(
                  label: 'حفظ القانون الروحي',
                  isSaving: loaded is ServantMemberRuleSaving,
                  error: loaded.ruleSaveError?.userMessage,
                  onSave: loaded is ServantMemberRuleLevelSaving
                      ? null
                      : () => unawaited(_cubit.saveRule()),
                ),
              _ => null,
            },
            body: AnimatedSwitcher(
              duration: switchDuration,
              switchInCurve: Easing.standard,
              switchOutCurve: Easing.standard,
              child: switch (state) {
                ServantMemberRuleLoading() => const NotebookSkeleton.page(
                  key: ServantMemberRuleScreenKeys.loading,
                  shape: NotebookSkeletonShape.rule,
                ),
                ServantMemberRuleComingSoon() =>
                  CoreStatusView.followUpComingSoon(
                    key: ServantMemberRuleScreenKeys.comingSoon,
                  ),
                ServantMemberRuleLoadFailed(:final error) =>
                  CoreStatusView.retryableError(
                    key: ServantMemberRuleScreenKeys.loadFailed,
                    title: 'تعذر تحميل القانون',
                    message: error.userMessage,
                    onRetry: () => unawaited(_cubit.loadRule()),
                  ),
                final ServantMemberRuleLoaded loaded => ServantMemberRuleView(
                  key: ServantMemberRuleScreenKeys.content,
                  state: loaded,
                  displayName: widget.person.displayName,
                  knownCohorts: [
                    widget.cohort,
                    ...SpiritualNotebookBootstrapCubit.I.state.cohorts,
                  ],
                  canAddItems: FeatureFlagsRepository
                      .I
                      .enableSpiritualNotebookGroupRules,
                ),
              },
            ),
          ),
        ),
      ),
    );
  }

  void _reportOutcome(BuildContext context, ServantMemberRuleState state) {
    final message = switch (state) {
      ServantMemberRuleSaved() => 'تم حفظ القانون الروحي',
      ServantMemberRuleLevelSaved(:final levelSince) =>
        levelSince.levelSavedFromDayInWords,
      ServantMemberRuleSaveFailed(
        ruleSaveError: final CoreForbiddenException error,
      ) =>
        error.ruleOrLevelSaveErrorInWords,
      ServantMemberRuleLevelSaveFailed(:final error) =>
        error.ruleOrLevelSaveErrorInWords,
      _ => null,
    };
    if (state.isRefused) {
      unawaited(SpiritualNotebookBootstrapCubit.I.load(force: true));
    }
    if (message == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, key: ServantMemberRuleScreenKeys.outcome),
      ),
    );
  }

  Future<void> _openLevelDialog(ServantMemberRuleLoaded loaded) async {
    if (!context.isCurrentRoute) return;
    final choice = await ServantLevelDialog.show(
      context,
      levels: SpiritualNotebookBootstrapCubit.I.state.program?.levels,
      current: loaded.levelChoice,
    );
    if (choice == null || !mounted) return;

    await _cubit.setLevel(level: choice.level, part: choice.part);
  }

  @override
  void dispose() {
    unawaited(_cubit.close());

    super.dispose();
  }
}

abstract final class ServantMemberRuleScreenKeys extends WidgetKeys {
  static const Key levelButton = ValueKey(
    (ServantMemberRuleScreenKeys, #levelButton),
  );
  static const Key savingLevel = ValueKey(
    (ServantMemberRuleScreenKeys, #savingLevel),
  );
  static const Key loading = ValueKey((ServantMemberRuleScreenKeys, #loading));
  static const Key comingSoon = ValueKey(
    (ServantMemberRuleScreenKeys, #comingSoon),
  );
  static const Key loadFailed = ValueKey(
    (ServantMemberRuleScreenKeys, #loadFailed),
  );
  static const Key content = ValueKey((ServantMemberRuleScreenKeys, #content));
  static const Key header = ValueKey((ServantMemberRuleScreenKeys, #header));
  static const Key groupItems = ValueKey(
    (ServantMemberRuleScreenKeys, #groupItems),
  );
  static const Key comingRule = ValueKey(
    (ServantMemberRuleScreenKeys, #comingRule),
  );
  static const Key ownRuleTakesOver = ValueKey(
    (ServantMemberRuleScreenKeys, #ownRuleTakesOver),
  );
  static const Key editor = ValueKey((ServantMemberRuleScreenKeys, #editor));
  static const Key addItem = ValueKey(
    (ServantMemberRuleScreenKeys, #addItem),
  );
  static const Key readOnlyRule = ValueKey(
    (ServantMemberRuleScreenKeys, #readOnlyRule),
  );
  static const Key outcome = ValueKey((ServantMemberRuleScreenKeys, #outcome));
}
