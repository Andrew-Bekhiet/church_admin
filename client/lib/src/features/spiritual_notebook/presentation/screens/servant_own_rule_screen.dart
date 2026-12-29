import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/own_items_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/own_items_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_own_rule_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_own_rule_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/own_items.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/core_api_exception_user_message.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/notebook_skeleton_shape.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/core_status_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/notebook_skeleton.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/own_items_section.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_rule_header.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_rule_read_only_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/rule_questions_access.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class ServantOwnRuleScreen extends ConsumerStatefulWidget {
  final String profileId;
  final String displayName;

  const ServantOwnRuleScreen({
    required this.profileId,
    required this.displayName,
    super.key,
  });

  @override
  ConsumerState<ServantOwnRuleScreen> createState() =>
      _ServantOwnRuleScreenState();
}

class _ServantOwnRuleScreenState extends ConsumerState<ServantOwnRuleScreen> {
  late final ServantOwnRuleCubit _cubit = ServantOwnRuleCubit(
    notebookApi: ref.read(coreNotebookApiProvider),
  );

  // None while items of his own are off, so nothing is asked of the Core.
  OwnItemsCubit? _ownItems;

  bool _isEditorOpen = false;

  @override
  void initState() {
    super.initState();
    unawaited(_cubit.load(widget.profileId));
    if (ref
        .read(spiritualNotebookBootstrapCubitProvider)
        .state
        .hasOwnItemsWith(ref.read(featureFlagsRepoProvider))) {
      final ownItems = _ownItems = OwnItemsCubit(
        profileId: widget.profileId,
        notebookApi: ref.read(coreNotebookApiProvider),
      );
      unawaited(ownItems.load());
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);
    final switchDuration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : Durations.medium2;
    final bootstrap = ref.read(spiritualNotebookBootstrapCubitProvider).state;
    // They say whether the class or service a rule comes from is which.
    final knownCohorts = [?bootstrap.selectedCohort, ...bootstrap.cohorts];

    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        appBar: AppBar(title: Text(texts.notebookRules.ownRule.title)),
        body: BlocBuilder<ServantOwnRuleCubit, ServantOwnRuleState>(
          builder: (_, state) {
            return AnimatedSwitcher(
              duration: switchDuration,
              switchInCurve: Easing.standard,
              switchOutCurve: Easing.standard,
              child: switch (state) {
                ServantOwnRuleLoading() => const NotebookSkeleton.page(
                  key: ServantOwnRuleScreenKeys.loading,
                  shape: NotebookSkeletonShape.rule,
                ),
                ServantOwnRuleLoadFailed(:final error) => CoreStatusView(
                  key: ServantOwnRuleScreenKeys.loadFailed,
                  icon: Symbols.error_outline,
                  title: texts.notebookRules.ownRule.loadFailed,
                  subtitle: error.userMessage,
                  actionLabel: texts.notebook.actions.retry,
                  onAction: () => unawaited(_cubit.load(widget.profileId)),
                ),
                ServantOwnRuleLoaded(:final rule) => RefreshIndicator(
                  key: ServantOwnRuleScreenKeys.ruleFor(rule),
                  onRefresh: _reload,
                  child: ListView(
                    padding: const EdgeInsetsDirectional.only(
                      start: 16,
                      top: 12,
                      end: 16,
                      bottom: 24,
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsetsDirectional.only(bottom: 12),
                        child: ServantRuleHeader(
                          displayName: widget.displayName,
                          rule: rule,
                          ownRule: true,
                          knownCohorts: knownCohorts,
                        ),
                      ),
                      if (_ownItems case final ownItems?)
                        BlocBuilder<OwnItemsCubit, OwnItemsState>(
                          bloc: ownItems,
                          builder: (_, own) => Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: 16,
                            children: [
                              ServantRuleReadOnlyView(
                                key: ServantOwnRuleScreenKeys.dayView,
                                weekdays: rule.weekdays,
                                knownCohorts: knownCohorts,
                                hidesOwnItems: own is OwnItemsLoaded,
                                isReadersOwn: true,
                              ),
                              OwnItemsSection(
                                state: own,
                                asksQuestions: bootstrap.hasRuleQuestionsWith(
                                  ref.read(featureFlagsRepoProvider),
                                ),
                                onAdd: () => unawaited(_openOwnItems()),
                                onItemTapped: (entry) => unawaited(
                                  _openOwnItems(entry.item.key),
                                ),
                                onRetry: () => unawaited(ownItems.load()),
                              ),
                            ],
                          ),
                        )
                      else
                        ServantRuleReadOnlyView(
                          weekdays: rule.weekdays,
                          knownCohorts: knownCohorts,
                          isReadersOwn: true,
                        ),
                    ],
                  ),
                ),
              },
            );
          },
        ),
      ),
    );
  }

  Future<void> _reload() async {
    await (
      _cubit.load(widget.profileId),
      _ownItems?.load() ?? Future<void>.value(),
    ).wait;
  }

  Future<void> _openOwnItems([String? itemKey]) async {
    // This router shows a pushed page a frame late: a field, not the route.
    if (_isEditorOpen) return;
    _isEditorOpen = true;
    try {
      final saved = await OwnItemsRoute(
        profileId: widget.profileId,
        itemKey: itemKey,
      ).pushForResult<OwnItems>(context);
      if (saved != null) _ownItems?.show(saved);
    } finally {
      _isEditorOpen = false;
    }
    if (mounted) await _reload();
  }

  @override
  void dispose() {
    unawaited(_cubit.close());
    unawaited(_ownItems?.close());

    super.dispose();
  }
}

abstract final class ServantOwnRuleScreenKeys extends WidgetKeys {
  static const Key loading = ValueKey((ServantOwnRuleScreenKeys, #loading));
  static const Key loadFailed = ValueKey(
    (ServantOwnRuleScreenKeys, #loadFailed),
  );
  static const Key dayView = ValueKey((ServantOwnRuleScreenKeys, #dayView));

  static Key ruleFor(RuleView rule) => ValueKey((
    ServantOwnRuleScreenKeys,
    #ruleFor,
    rule.source,
    rule.effectiveDate,
  ));
}
