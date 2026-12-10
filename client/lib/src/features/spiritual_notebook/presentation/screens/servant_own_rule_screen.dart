import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class ServantOwnRuleScreen extends StatefulWidget {
  final String profileId;
  final String displayName;

  const ServantOwnRuleScreen({
    required this.profileId,
    required this.displayName,
    super.key,
  });

  @override
  State<ServantOwnRuleScreen> createState() => _ServantOwnRuleScreenState();
}

class _ServantOwnRuleScreenState extends State<ServantOwnRuleScreen> {
  late final ServantOwnRuleCubit _cubit = ServantOwnRuleCubit();

  @override
  void initState() {
    super.initState();
    unawaited(_cubit.load(widget.profileId));
  }

  @override
  Widget build(BuildContext context) {
    final switchDuration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : Durations.medium2;
    final bootstrap = SpiritualNotebookBootstrapCubit.I.state;
    // They say whether the class or service a rule comes from is which.
    final knownCohorts = [?bootstrap.selectedCohort, ...bootstrap.cohorts];

    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        appBar: AppBar(title: const Text('قانوني الروحي')),
        body: BlocBuilder<ServantOwnRuleCubit, ServantOwnRuleState>(
          builder: (context, state) {
            return AnimatedSwitcher(
              duration: switchDuration,
              switchInCurve: Easing.standard,
              switchOutCurve: Easing.standard,
              child: switch (state) {
                ServantOwnRuleLoading() => const Center(
                  key: ServantOwnRuleScreenKeys.loading,
                  child: CircularProgressIndicator(),
                ),
                ServantOwnRuleLoadFailed(:final error) => CoreStatusView(
                  key: ServantOwnRuleScreenKeys.loadFailed,
                  icon: Symbols.error_outline,
                  title: 'تعذر تحميل القانون الروحي',
                  subtitle: error.userMessage,
                  actionLabel: 'إعادة المحاولة',
                  onAction: () => unawaited(_cubit.load(widget.profileId)),
                ),
                ServantOwnRuleLoaded(:final rule) => RefreshIndicator(
                  key: ValueKey(
                    'own_rule_${rule.source}_${rule.effectiveDate}',
                  ),
                  onRefresh: () => _cubit.load(widget.profileId),
                  child: ListView(
                    padding: const EdgeInsetsDirectional.only(
                      start: 16,
                      top: 12,
                      end: 16,
                      bottom: 24,
                    ),
                    children: [
                      ServantOwnRuleHeader(
                        displayName: widget.displayName,
                        sourceLabel:
                            rule.fullRuleSource?.origin(known: knownCohorts) ??
                            rule.source.label,
                        setByLine: _setByLine(rule),
                        upcomingDate: switch (rule.upcoming) {
                          final upcoming? => upcoming.effectiveDate ?? '',
                          null => null,
                        },
                      ),
                      for (final weekday in rule.weekdays)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(top: 12),
                          child: ServantRuleWeekdayCard(
                            key: ServantOwnRuleScreenKeys.weekdayCardFor(
                              weekday.weekday,
                            ),
                            weekday: weekday,
                            knownCohorts: knownCohorts,
                          ),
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

  /// Who set [rule], and from which day.
  String _setByLine(RuleView rule) => [
    _setByLabel(rule),
    if (rule.effectiveDate case final date?) 'من يوم: ${date.leftToRightDate}',
  ].join(' · ');

  /// Who set [rule]. The own-profile route names no one (`set_by` holds a
  /// Core `account_id` only), so a personal rule shows as «شخصي».
  String _setByLabel(RuleView rule) => switch (rule) {
    RuleView(:final setByName?) => 'حطّه $setByName',
    RuleView(setByKind: 'program') => 'من البرنامج',
    _ => 'شخصي',
  };

  @override
  void dispose() {
    unawaited(_cubit.close());

    super.dispose();
  }
}

abstract final class ServantOwnRuleScreenKeys extends WidgetKeys {
  static const Key loading = ValueKey((ServantOwnRuleScreenKeys, #loading));
  static const Key loadFailed = ValueKey(
    (ServantOwnRuleScreenKeys, #loadFailed),
  );

  static Key weekdayCardFor(int weekday) =>
      ValueKey((ServantOwnRuleScreenKeys, #weekdayCardFor, weekday));
}
