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

  bool _isPageOpen = false;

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
              onEnd: (rule) => unawaited(_endRule(rule)),
              onOpen: onOpen == null
                  ? null
                  : (rule, inheritedFrom) => unawaited(
                      _openPageOnce(() => onOpen(rule, inheritedFrom)),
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
    if (await _openPageOnce(open) && mounted) await _cubit.load();
  }

  /// Whether [open] ran: nothing is opened over a page on its way.
  Future<bool> _openPageOnce(Future<void> Function() open) async {
    if (_isPageOpen) return false;
    _isPageOpen = true;
    try {
      await open();
    } finally {
      _isPageOpen = false;
    }

    return true;
  }

  Future<void> _endRule(GroupRule rule) async {
    if (!context.isCurrentRoute) return;
    if (rule.earliestLastDayOn(CairoDay.today()) == null) {
      return _sayRuleIsOver();
    }
    var lastDay = await EndGroupRuleDialog.show(context, rule: rule);
    var isDayChanged = false;
    while (lastDay != null) {
      if (!mounted) return;
      final today = CairoDay.today();
      final earliest = rule.earliestLastDayOn(today);
      if (earliest == null) return _sayRuleIsOver();
      // A day that has passed meanwhile gives way to today.
      if (lastDay.daysSince(earliest) < 0) lastDay = earliest;
      // What tells a cohort's rules apart: the kind and whom it reaches.
      final which = [
        (rule.current.mode ?? rule.mode).label,
        ?rule.audiences.inWords,
      ].join('، ');
      final words = rule.endInWords(lastDay, today: today);
      final isConfirmed = await showDialog<bool>(
        context: context,
        builder: (_) => ConfirmationDialog(
          title: 'تنهي ${rule.title}؟',
          explanation: [
            which,
            if (isDayChanged) 'اليوم اتغيّر، راجع وأكّد تاني.',
            words,
          ].join('\n'),
          confirmLabel: 'أنهيه',
        ),
      );
      if (isConfirmed != true || !mounted) return;
      // The question said [today]: past midnight it is asked again.
      if (CairoDay.today() == today) return _cubit.endRule(rule, lastDay);
      isDayChanged = true;
    }
  }

  Future<void> _sayRuleIsOver() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('القانون خلص', key: CohortRulesScreenKeys.outcome),
      ),
    );

    return _cubit.load();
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
