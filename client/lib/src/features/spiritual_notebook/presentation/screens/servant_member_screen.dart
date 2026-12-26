import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// A cohort member's page, the «كراسة». [cohort] is the one the servant follows
/// him through: encouragement goes through it.
class ServantMemberScreen extends StatefulWidget {
  final CoreCohort cohort;
  final ResolvedPersonInfo person;

  const ServantMemberScreen({
    required this.cohort,
    required this.person,
    super.key,
  });

  @override
  State<ServantMemberScreen> createState() => _ServantMemberScreenState();
}

class _ServantMemberScreenState extends State<ServantMemberScreen> {
  late final ServantMemberCubit _cubit = ServantMemberCubit();
  bool _isSheetOpen = false;

  @override
  void initState() {
    super.initState();
    unawaited(_cubit.loadPerson(widget.person.personRef));
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);
    final switchDuration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : Durations.medium2;
    final bootstrap = SpiritualNotebookBootstrapCubit.I.state;
    final treeStages =
        bootstrap.program?.treeStages ?? const <ProgramTreeStageDef>[];
    // They say whether the class or service a rule comes from is which.
    final knownCohorts = [widget.cohort, ...bootstrap.cohorts];
    // With group rules on, «قانونه الروحي» in the page opens his rule; off,
    // the app bar's button does, as before.
    final groupRulesOn =
        FeatureFlagsRepository.I.enableSpiritualNotebookGroupRules;

    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.person.displayName),
              Text(
                widget.cohort.name,
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          actions: [
            BlocBuilder<ServantMemberCubit, ServantMemberState>(
              builder: (context, state) {
                // The page without his progress has no card: the button
                // still opens his rule there.
                final showsRuleButton =
                    !groupRulesOn ||
                    state is ServantMemberUnlinked ||
                    state is ServantMemberLoadFailed;
                if (!showsRuleButton) return const SizedBox.shrink();

                return IconButton(
                  key: ServantMemberScreenKeys.ruleButton,
                  tooltip: 'القانون والمستوى',
                  icon: const Icon(Symbols.tune),
                  onPressed: () => unawaited(
                    _openRule(
                      context,
                      state is ServantMemberLoaded ? state.summary : null,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        body: BlocConsumer<ServantMemberCubit, ServantMemberState>(
          // His rule read again keeps the state's kind: what it reports was
          // already reported.
          listenWhen: (previous, current) =>
              previous.runtimeType != current.runtimeType,
          listener: _reportOutcome,
          builder: (context, state) => AnimatedSwitcher(
            duration: switchDuration,
            switchInCurve: Easing.standard,
            switchOutCurve: Easing.standard,
            child: switch (state) {
              ServantMemberLoading() => const NotebookSkeleton.page(
                key: ServantMemberScreenKeys.loading,
                shape: NotebookSkeletonShape.person,
              ),
              ServantMemberComingSoon() => CoreStatusView.followUpComingSoon(
                key: ServantMemberScreenKeys.comingSoon,
              ),
              ServantMemberNotSynced() => const CoreStatusView(
                key: ServantMemberScreenKeys.notSynced,
                icon: Symbols.hourglass_top,
                title: 'لسه بيتجهز، جرّب بعدين',
                subtitle: 'بيانات المخدوم لسه موصلتش للنوتة الروحية.',
              ),
              ServantMemberFeatureDisabled() => const CoreStatusView(
                key: ServantMemberScreenKeys.featureDisabled,
                icon: Symbols.visibility_off,
                title: 'النوتة مقفولة للخدمة دي',
                subtitle: 'ميزة النوتة الروحية مش مفعّلة حالياً للمخدوم ده.',
              ),
              ServantMemberLoadFailed(:final error) =>
                CoreStatusView.retryableError(
                  key: ServantMemberScreenKeys.loadFailed,
                  title: 'تعذر تحميل بيانات المخدوم',
                  message: error.userMessage,
                  onRetry: () =>
                      unawaited(_cubit.loadPerson(widget.person.personRef)),
                ),
              ServantMemberUnlinked() => const CoreStatusView(
                key: ServantMemberScreenKeys.unlinked,
                icon: Symbols.smartphone,
                title: 'لسه مفعّلش الأبلكيشن',
                subtitle: 'أول ما يسجّل ويدخل في فصلك هتظهر متابعته هنا.',
              ),
              final ServantMemberLoaded loaded => ServantMemberContent(
                key: ServantMemberScreenKeys.content,
                person: widget.person,
                summary: loaded.summary,
                treeStages: treeStages,
                lastSevenDays: loaded.lastSevenDays,
                medals: loaded.medals,
                isSendingEncouragement: loaded is ServantMemberEncouraging,
                encouragementSent: loaded is ServantMemberEncouraged,
                ruleSummary: loaded.rule?.summaryInWords(known: knownCohorts),
                onRefresh: () => _cubit.loadPerson(widget.person.personRef),
                onSendEncouragement: widget.cohort.isServantsCohort
                    ? null
                    : () => unawaited(_sendEncouragement(context)),
                onOpenMedals: () => _openMedals(context, loaded.medals),
                onOpenRule: groupRulesOn
                    ? () => unawaited(_openRule(context, loaded.summary))
                    : null,
                onDaySelected: (day) =>
                    unawaited(_openDayDetails(context, day, knownCohorts)),
                onCall: (phone) =>
                    unawaited(LauncherService.I.launchCall(phone)),
              ),
            },
          ),
        ),
      ),
    );
  }

  /// Says why an encouragement did not go, and reloads the cohorts when the
  /// Core no longer lets him follow this person.
  void _reportOutcome(BuildContext context, ServantMemberState state) {
    if (state
        case ServantMemberLoadFailed(
              error: CoreForbiddenException(),
            ) ||
            ServantMemberEncourageFailed(error: CoreForbiddenException())) {
      unawaited(SpiritualNotebookBootstrapCubit.I.load(force: true));
    }
    final message = switch (state) {
      ServantMemberEncouragementSkipped(reason: 'not_linked') =>
        'لسه مفعّلش الأبلكيشن، التشجيع ما اتبعتش',
      ServantMemberEncouragementSkipped() => 'تعذر إرسال التشجيع',
      ServantMemberEncourageFailed(error: CoreRateLimitedException()) =>
        'وصلت للحد اليومي للتشجيع (٥ مرات يومياً)',
      ServantMemberEncourageFailed(:final error) => error.userMessage,
      _ => null,
    };
    if (message == null) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _sendEncouragement(BuildContext context) async {
    if (_isSheetOpen) return;
    _isSheetOpen = true;
    final String? text;
    try {
      text = await EncouragementSheet.show(
        context,
        title: 'تشجيع لـ ${widget.person.firstName}',
      );
    } finally {
      _isSheetOpen = false;
    }
    if (text == null || !context.mounted) return;

    await _cubit.sendEncouragement(
      cohortId: widget.cohort.id,
      personRef: widget.person.personRef,
      text: text,
    );
  }

  /// Opens his rule and level, and reads his rule again when it closes, as
  /// it may have changed there. [summary] is none while his page is not
  /// read.
  Future<void> _openRule(BuildContext context, PersonSummary? summary) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ServantMemberRuleScreen(
          person: widget.person,
          cohort: widget.cohort,
          level: summary?.level,
          part: summary?.part,
        ),
      ),
    );
    await _cubit.reloadRule(widget.person.personRef);
  }

  void _openMedals(BuildContext context, MedalCollection medals) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ServantMemberMedalsScreen(
          title: 'أوسمة ${widget.person.firstName}',
          medals: medals,
        ),
      ),
    );
  }

  /// His marks on [day]; [knownCohorts] say whether a rule that raised a
  /// target is a class's or a service's.
  Future<void> _openDayDetails(
    BuildContext context,
    String day,
    List<CoreCohort> knownCohorts,
  ) async {
    if (_isSheetOpen) return;
    _isSheetOpen = true;
    try {
      final dayView = await _cubit.tryFetchPersonDay(
        widget.person.personRef,
        day,
      );
      if (!context.mounted) return;
      if (dayView == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذر تحميل علامات اليوم')),
        );

        return;
      }

      await showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (context) => ListView(
          shrinkWrap: true,
          padding: const EdgeInsetsDirectional.only(
            start: 16,
            end: 16,
            bottom: 24,
          ),
          children: [
            Text(
              'علامات يوم ${dayView.day.leftToRightDate}',
              key: ServantMemberScreenKeys.dayMarksTitle,
              style: TextTheme.of(context).titleLarge,
            ),
            const SizedBox(height: 12),
            for (final item in dayView.items)
              ListTile(
                leading: Icon(
                  item.reading == null
                      ? NotebookItemCatalog.iconFor(item.key)
                      : Symbols.menu_book,
                ),
                title: Text(
                  item.name,
                  key: ServantMemberScreenKeys.dayItemNameFor(item.key),
                ),
                subtitle: switch (item.raisedInWords(known: knownCohorts)) {
                  final raised? => Text(
                    raised,
                    key: ServantMemberScreenKeys.dayItemRaisedFor(item.key),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  null => null,
                },
                trailing: Text(
                  '${item.value.inArabicDigits} / ${item.target.inArabicDigits}',
                ),
              ),
          ],
        ),
      );
    } finally {
      _isSheetOpen = false;
    }
  }

  @override
  void dispose() {
    unawaited(_cubit.close());

    super.dispose();
  }
}

abstract final class ServantMemberScreenKeys extends WidgetKeys {
  static const Key ruleButton = ValueKey((
    ServantMemberScreenKeys,
    #ruleButton,
  ));
  static const Key loading = ValueKey((ServantMemberScreenKeys, #loading));
  static const Key comingSoon = ValueKey(
    (ServantMemberScreenKeys, #comingSoon),
  );
  static const Key notSynced = ValueKey((ServantMemberScreenKeys, #notSynced));
  static const Key featureDisabled = ValueKey(
    (ServantMemberScreenKeys, #featureDisabled),
  );
  static const Key loadFailed = ValueKey(
    (ServantMemberScreenKeys, #loadFailed),
  );
  static const Key unlinked = ValueKey((ServantMemberScreenKeys, #unlinked));
  static const Key content = ValueKey((ServantMemberScreenKeys, #content));
  static const Key dayMarksTitle = ValueKey(
    (ServantMemberScreenKeys, #dayMarksTitle),
  );
  static Key dayItemNameFor(String itemKey) =>
      ValueKey((ServantMemberScreenKeys, #dayItemNameFor, itemKey));
  static Key dayItemRaisedFor(String itemKey) =>
      ValueKey((ServantMemberScreenKeys, #dayItemRaisedFor, itemKey));
}
