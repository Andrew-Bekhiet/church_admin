import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/utils/current_route.dart';
import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/cohort_rules_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/cohort_rules_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/pending_actions_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/cohort_rules_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/core_api_exception_user_message.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/core_cohort_kind_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/group_audiences_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/group_rule_end_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/group_rule_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/notebook_skeleton_shape.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/opens_one_page_at_a_time.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/core_status_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/end_group_rule_dialog.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/notebook_skeleton.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/rule_questions_access.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// «قانون <الفصل>»: the rules a class or a service has, and those of the
/// service above it. A card's «إنهاء» asks for the last day.
///
/// The rule editor is reached through [onCreate] and [onEdit], which the
/// route wires, with the program items a rule on the cohort may hold (none
/// from an older Core); the list is read again when the editor returns.
/// Without them there is no «قانون جديد» and no «تعديل».
class CohortRulesScreen extends ConsumerStatefulWidget {
  final CoreCohort cohort;

  /// Opens the editor on a new rule; completes when it closes.
  final Future<void> Function(List<RuleItem> offered)? onCreate;

  /// Opens the editor on a rule; completes when it closes.
  final Future<void> Function(GroupRule rule, List<RuleItem> offered)? onEdit;

  final Future<void> Function(GroupRule rule)? onOpen;

  const CohortRulesScreen({
    required this.cohort,
    this.onCreate,
    this.onEdit,
    this.onOpen,
    super.key,
  });

  @override
  ConsumerState<CohortRulesScreen> createState() => _CohortRulesScreenState();
}

class _CohortRulesScreenState extends ConsumerState<CohortRulesScreen>
    with OpensOnePageAtATime {
  late final CohortRulesCubit _cubit = CohortRulesCubit(
    cohort: widget.cohort,
    groupRulesApi: ref.read(coreGroupRulesApiProvider),
    featureFlags: ref.read(featureFlagsRepoProvider),
  );

  final _pending = PendingActionsCubit();

  @override
  void initState() {
    super.initState();
    unawaited(_cubit.load());
  }

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);
    final onCreate = widget.onCreate;
    final onEdit = widget.onEdit;
    final onOpen = widget.onOpen;

    return BlocProvider.value(
      value: _cubit,
      child: BlocConsumer<CohortRulesCubit, CohortRulesState>(
        listener: _reportOutcome,
        builder: (_, state) => Scaffold(
          appBar: AppBar(
            title: Text(
              texts.notebookRules.groupRules.title(
                cohortName: widget.cohort.name,
              ),
            ),
          ),
          floatingActionButton: switch (state) {
            CohortRulesLoaded(canSetRule: true, :final offered)
                when onCreate != null =>
              FloatingActionButton.extended(
                key: CohortRulesScreenKeys.newRule,
                onPressed: () =>
                    unawaited(_openEditor(() => onCreate(offered))),
                icon: const Icon(Symbols.add),
                label: Text(texts.notebookRules.groupRules.add),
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
              title:
                  widget.cohort.kind.rulesLabelIn(texts) ??
                  texts.notebookRules.groupRules.fallbackTitle,
              subtitle: texts.notebookRules.groupRules.featureOff,
            ),
            CohortRulesLoadFailed(:final error) =>
              CoreStatusView.retryableError(
                key: CohortRulesScreenKeys.loadFailed,
                title: texts.notebookRules.groupRules.loadFailed,
                message: error.userMessage,
                onRetry: () => unawaited(_cubit.load()),
              ),
            final CohortRulesLoaded loaded =>
              BlocBuilder<PendingActionsCubit, Set<Object>>(
                key: CohortRulesScreenKeys.content,
                bloc: _pending,
                builder: (_, pending) => CohortRulesView(
                  cohort: widget.cohort,
                  state: loaded,
                  endingRuleIds: pending.whereType<String>().toSet(),
                  onEdit: onEdit == null
                      ? null
                      : (rule) => unawaited(
                          _openEditor(() => onEdit(rule, loaded.offered)),
                        ),
                  onEnd: (rule) => unawaited(_endRule(rule)),
                  onOpen: onOpen == null
                      ? null
                      : (rule) => unawaited(
                          openPageUnlessOneIsOpen(() => onOpen(rule)),
                        ),
                ),
              ),
          },
        ),
      ),
    );
  }

  void _reportOutcome(BuildContext context, CohortRulesState state) {
    final message = switch (state) {
      CohortRuleEnded() => Translations.of(
        context,
      ).notebookRules.groupRules.ended,
      CohortRuleEndFailed(error: CoreFeatureDisabledException()) =>
        Translations.of(context).notebookRules.groupRules.featureOff,
      CohortRuleEndFailed(:final error) ||
      CohortRulesEndedLoadFailed(:final error) => error.userMessage,
      _ => null,
    };
    if (message == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message, key: CohortRulesScreenKeys.outcome)),
    );
  }

  Future<void> _openEditor(Future<void> Function() open) =>
      openPageUnlessOneIsOpen(open, onClosed: (_) => _cubit.load());

  Future<void> _endRule(GroupRule rule) async {
    final texts = Translations.of(context);

    if (!context.isCurrentRoute) return;
    if (rule.earliestLastDayOn(CairoDay.today()) == null) {
      return _sayRuleIsOver();
    }
    final bootstrap = ref.read(spiritualNotebookBootstrapCubitProvider);
    final featureFlags = ref.read(featureFlagsRepoProvider);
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
        texts.notebookRules.groupRules.mode(mode: rule.currentMode),
        ?rule.audiences.inWords,
      ].join(texts.notebook.listSeparator);
      final words = rule.endInWords(
        lastDay,
        today: today,
        keepsAnswers: bootstrap.state.hasRuleQuestionsWith(featureFlags),
      );
      final isConfirmed = await showDialog<bool>(
        context: context,
        builder: (_) => ConfirmationDialog(
          title: texts.notebookRules.endDialog.confirmTitle(
            rule: rule.titleIn(texts),
          ),
          explanation: [
            which,
            if (isDayChanged) texts.notebookRules.endDialog.dayChanged,
            words,
          ].join('\n'),
          confirmLabel: texts.notebookRules.endDialog.confirm,
        ),
      );
      if (isConfirmed != true || !mounted) return;
      // The question said [today]: past midnight it is asked again.
      if (CairoDay.today() == today) {
        final day = lastDay;

        return _pending.run(rule.id, () => _cubit.endRule(rule, day));
      }
      isDayChanged = true;
    }
  }

  Future<void> _sayRuleIsOver() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          Translations.of(context).notebookRules.groupRules.over,
          key: CohortRulesScreenKeys.outcome,
        ),
      ),
    );

    return _cubit.load();
  }

  @override
  void dispose() {
    unawaited(_cubit.close());
    unawaited(_pending.close());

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
