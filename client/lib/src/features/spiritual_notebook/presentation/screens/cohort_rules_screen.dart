import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// «قانون <الفصل>»: the rules a class or a service has, and those of the
/// service above it. A card's «إنهاء» asks for the last day.
///
/// The rule editor is reached through [onCreate] and [onEdit], which the
/// route wires, with the program items a rule on the cohort may hold (none
/// from an older Core); the list is read again when the editor returns.
/// Without them there is no «قانون جديد» and no «تعديل».
class CohortRulesScreen extends StatefulWidget {
  static const String featureOffMessage = 'الميزة دي لسه مش متاحة';

  final CoreCohort cohort;

  /// Opens the editor on a new rule; completes when it closes.
  final Future<void> Function(List<RuleItem> offered)? onCreate;

  /// Opens the editor on a rule; completes when it closes.
  final Future<void> Function(GroupRule rule, List<RuleItem> offered)? onEdit;

  final Future<void> Function(GroupRule rule, String? inheritedFrom)? onOpen;

  const CohortRulesScreen({
    required this.cohort,
    this.onCreate,
    this.onEdit,
    this.onOpen,
    super.key,
  });

  @override
  State<CohortRulesScreen> createState() => _CohortRulesScreenState();
}

class _CohortRulesScreenState extends State<CohortRulesScreen> {
  late final CohortRulesCubit _cubit = CohortRulesCubit(cohort: widget.cohort);

  bool _isDialogOpen = false;
  bool _isRuleOpen = false;

  @override
  void initState() {
    super.initState();
    unawaited(_cubit.load());
  }

  @override
  Widget build(BuildContext context) {
    final onCreate = widget.onCreate;
    final onEdit = widget.onEdit;
    final onOpen = widget.onOpen;

    return BlocProvider.value(
      value: _cubit,
      child: BlocConsumer<CohortRulesCubit, CohortRulesState>(
        listener: _reportOutcome,
        builder: (context, state) => Scaffold(
          appBar: AppBar(title: Text('قانون ${widget.cohort.name}')),
          floatingActionButton: switch (state) {
            CohortRulesLoaded(canSetRule: true, :final offered)
                when onCreate != null =>
              FloatingActionButton.extended(
                key: CohortRulesScreenKeys.newRule,
                onPressed: () =>
                    unawaited(_openEditor(() => onCreate(offered))),
                icon: const Icon(Symbols.add),
                label: const Text('قانون جديد'),
              ),
            _ => null,
          },
          body: switch (state) {
            CohortRulesLoading() => const NotebookSkeleton.page(
              key: CohortRulesScreenKeys.loading,
              shape: NotebookSkeletonShape.cards,
            ),
            CohortRulesFeatureDisabled() => CoreStatusView(
              key: CohortRulesScreenKeys.featureDisabled,
              icon: Symbols.schedule,
              title: widget.cohort.kind.rulesLabel ?? 'القوانين',
              subtitle: CohortRulesScreen.featureOffMessage,
            ),
            CohortRulesLoadFailed(:final error) =>
              CoreStatusView.retryableError(
                key: CohortRulesScreenKeys.loadFailed,
                title: 'تعذر تحميل القوانين',
                message: error.userMessage,
                onRetry: () => unawaited(_cubit.load()),
              ),
            final CohortRulesLoaded loaded => CohortRulesView(
              key: CohortRulesScreenKeys.content,
              cohort: widget.cohort,
              state: loaded,
              onEdit: onEdit == null
                  ? null
                  : (rule) => unawaited(
                      _openEditor(() => onEdit(rule, loaded.offered)),
                    ),
              onEnd: (rule) => unawaited(_endRule(context, rule, loaded.today)),
              onOpen: onOpen == null
                  ? null
                  : (rule, inheritedFrom) => unawaited(
                      _openRuleOnce(() => onOpen(rule, inheritedFrom)),
                    ),
            ),
          },
        ),
      ),
    );
  }

  void _reportOutcome(BuildContext context, CohortRulesState state) {
    final message = switch (state) {
      CohortRuleEnded() => 'تم إنهاء القانون',
      CohortRuleEndFailed(error: CoreFeatureDisabledException()) =>
        CohortRulesScreen.featureOffMessage,
      CohortRuleEndFailed(:final error) ||
      CohortRulesEndedLoadFailed(:final error) => error.userMessage,
      _ => null,
    };
    if (message == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message, key: CohortRulesScreenKeys.outcome)),
    );
  }

  Future<void> _openEditor(Future<void> Function() open) async {
    await open();
    if (mounted) await _cubit.load();
  }

  Future<void> _openRuleOnce(Future<void> Function() open) async {
    if (_isRuleOpen) return;
    _isRuleOpen = true;
    try {
      await open();
    } finally {
      _isRuleOpen = false;
    }
  }

  Future<void> _endRule(
    BuildContext context,
    GroupRule rule,
    CairoDay today,
  ) async {
    if (_isDialogOpen) return;
    _isDialogOpen = true;
    final CairoDay? endsOn;
    try {
      endsOn = await EndGroupRuleDialog.show(
        context,
        rule: rule,
        today: today,
      );
    } finally {
      _isDialogOpen = false;
    }
    if (endsOn == null || !context.mounted) return;

    await _cubit.endRule(rule, endsOn);
  }

  @override
  void dispose() {
    unawaited(_cubit.close());

    super.dispose();
  }
}

abstract final class CohortRulesScreenKeys extends WidgetKeys {
  static const Key loading = ValueKey((CohortRulesScreenKeys, #loading));
  static const Key featureDisabled = ValueKey(
    (CohortRulesScreenKeys, #featureDisabled),
  );
  static const Key loadFailed = ValueKey((CohortRulesScreenKeys, #loadFailed));
  static const Key content = ValueKey((CohortRulesScreenKeys, #content));
  static const Key newRule = ValueKey((CohortRulesScreenKeys, #newRule));
  static const Key outcome = ValueKey((CohortRulesScreenKeys, #outcome));
}
