import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// A cohort member's rule and level, «القانون». Only a servant with `set_rule`
/// on [cohort] sees the editor and the level button.
class ServantMemberRuleScreen extends StatefulWidget {
  final ResolvedPersonInfo person;
  final CoreCohort cohort;

  /// His level and part as last read; null when not known.
  final int? level;
  final int? part;

  const ServantMemberRuleScreen({
    required this.person,
    required this.cohort,
    this.level,
    this.part,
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
    level: widget.level,
    part: widget.part,
  );

  bool _isDialogOpen = false;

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
        builder: (context, state) => Scaffold(
          appBar: AppBar(
            title: Text('قانون ${widget.person.firstName}'),
            actions: [
              if (state case final ServantMemberRuleLoaded loaded
                  when loaded.canSetRule)
                IconButton(
                  key: ServantMemberRuleScreenKeys.levelButton,
                  tooltip: 'تعديل المستوى',
                  icon: const Icon(Symbols.stairs),
                  onPressed: loaded is ServantMemberRuleSaving
                      ? null
                      : () => unawaited(_openLevelDialog(context, loaded)),
                ),
            ],
          ),
          body: AnimatedSwitcher(
            duration: switchDuration,
            switchInCurve: Easing.standard,
            switchOutCurve: Easing.standard,
            child: switch (state) {
              ServantMemberRuleLoading() => const Center(
                key: ServantMemberRuleScreenKeys.loading,
                child: CircularProgressIndicator(),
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
                knownCohorts: [
                  widget.cohort,
                  ...SpiritualNotebookBootstrapCubit.I.state.cohorts,
                ],
                onAddItem:
                    FeatureFlagsRepository.I.enableSpiritualNotebookGroupRules
                    ? () => unawaited(_addItem(context))
                    : null,
              ),
            },
          ),
        ),
      ),
    );
  }

  void _reportOutcome(BuildContext context, ServantMemberRuleState state) {
    final message = switch (state) {
      ServantMemberRuleSaved() => 'تم حفظ القانون الروحي',
      ServantMemberLevelSaved(:final levelSince) =>
        'تم تحديث المستوى ويبدأ من ${levelSince.leftToRightDate}',
      ServantMemberRuleSaveFailed(error: CoreForbiddenException()) =>
        'ليست لديك صلاحية تعديل القانون والمستوى',
      ServantMemberRuleSaveFailed(:final error) => error.userMessage,
      _ => null,
    };
    if (state
        case ServantMemberRuleSaveFailed(
              error: CoreForbiddenException(),
            ) ||
            ServantMemberRuleLoadFailed(error: CoreForbiddenException())) {
      unawaited(SpiritualNotebookBootstrapCubit.I.load(force: true));
    }
    if (message == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, key: ServantMemberRuleScreenKeys.outcome),
      ),
    );
  }

  /// «+ بند» on his own rule: a free item or a reading. Every program item
  /// already shows in his editor, on or off, so «بند من القانون» has none
  /// to add.
  Future<void> _addItem(BuildContext context) async {
    final item = await showModalBottomSheet<NewRuleItem>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) =>
          BlocBuilder<ServantMemberRuleCubit, ServantMemberRuleState>(
            bloc: _cubit,
            builder: (context, state) => AddRuleItemSheet(
              programItems: const [],
              books: switch (state) {
                ServantMemberRuleLoaded(:final books) => books,
                _ => null,
              },
              booksFailed: switch (state) {
                ServantMemberRuleLoaded(:final booksError) =>
                  booksError != null,
                _ => false,
              },
              onLoadBooks: () => unawaited(_cubit.loadBooks()),
            ),
          ),
    );
    if (item != null) _cubit.addItem(item);
  }

  Future<void> _openLevelDialog(
    BuildContext context,
    ServantMemberRuleLoaded loaded,
  ) async {
    if (_isDialogOpen) return;
    _isDialogOpen = true;
    final LevelChoice? choice;
    try {
      choice = await ServantLevelDialog.show(
        context,
        levels:
            SpiritualNotebookBootstrapCubit.I.state.program?.levels ??
            ProgramLevelsDef.fromJson(const {}),
        current: LevelChoice(level: loaded.level ?? 1, part: loaded.part ?? 1),
      );
    } finally {
      _isDialogOpen = false;
    }
    if (choice == null || !context.mounted) return;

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
  static const Key loading = ValueKey((ServantMemberRuleScreenKeys, #loading));
  static const Key comingSoon = ValueKey(
    (ServantMemberRuleScreenKeys, #comingSoon),
  );
  static const Key loadFailed = ValueKey(
    (ServantMemberRuleScreenKeys, #loadFailed),
  );
  static const Key content = ValueKey((ServantMemberRuleScreenKeys, #content));
  static const Key ruleSource = ValueKey(
    (ServantMemberRuleScreenKeys, #ruleSource),
  );
  static const Key groupItems = ValueKey(
    (ServantMemberRuleScreenKeys, #groupItems),
  );
  static const Key ruleSince = ValueKey(
    (ServantMemberRuleScreenKeys, #ruleSince),
  );
  static const Key upcomingRule = ValueKey(
    (ServantMemberRuleScreenKeys, #upcomingRule),
  );
  static const Key upcomingRuleStart = ValueKey(
    (ServantMemberRuleScreenKeys, #upcomingRuleStart),
  );
  static const Key ownRuleTakesOver = ValueKey(
    (ServantMemberRuleScreenKeys, #ownRuleTakesOver),
  );
  static const Key editor = ValueKey((ServantMemberRuleScreenKeys, #editor));
  static const Key readOnlyRule = ValueKey(
    (ServantMemberRuleScreenKeys, #readOnlyRule),
  );
  static const Key outcome = ValueKey((ServantMemberRuleScreenKeys, #outcome));
}
