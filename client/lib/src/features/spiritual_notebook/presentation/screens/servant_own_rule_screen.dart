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
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);
    final switchDuration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : Durations.medium2;

    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        appBar: AppBar(title: const Text('قانوني الروحي')),
        body: BlocBuilder<ServantOwnRuleCubit, ServantRuleState>(
          builder: (context, state) {
            final rule = state.rule;

            return AnimatedSwitcher(
              duration: switchDuration,
              switchInCurve: Easing.standard,
              switchOutCurve: Easing.standard,
              child: state.isLoading && rule == null
                  ? const Center(
                      key: ValueKey('loading'),
                      child: CircularProgressIndicator(),
                    )
                  : rule == null
                  ? CoreStatusView(
                      key: const ValueKey('error'),
                      icon: Symbols.error_outline,
                      title: 'تعذر تحميل القانون الروحي',
                      subtitle: state.errorMessage ?? 'جرّب تاني.',
                      actionLabel: 'إعادة المحاولة',
                      onAction: () => unawaited(_cubit.load(widget.profileId)),
                    )
                  : RefreshIndicator(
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
                          Card.outlined(
                            child: Padding(
                              padding: const EdgeInsetsDirectional.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 4,
                                children: [
                                  Text(
                                    widget.displayName,
                                    style: textTheme.titleMedium,
                                  ),
                                  Text(
                                    rule.source == 'personal'
                                        ? 'قانون شخصي'
                                        : 'قانون المرحلة الافتراضي',
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: colorScheme.primary,
                                    ),
                                  ),
                                  Text(
                                    [
                                      _setByLabel(rule),
                                      if (rule.effectiveDate case final date?)
                                        'من يوم: $date',
                                    ].join(' · '),
                                    key: ServantOwnRuleScreenKeys.setBy,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (rule.upcoming case final upcoming?)
                            Padding(
                              padding: const EdgeInsetsDirectional.only(
                                top: 10,
                              ),
                              child: Card.filled(
                                key: ServantOwnRuleScreenKeys.upcomingBanner,
                                color: colorScheme.primaryContainer,
                                child: ListTile(
                                  leading: Icon(
                                    Symbols.event,
                                    color: colorScheme.onPrimaryContainer,
                                  ),
                                  title: Text(
                                    'قانون جديد يبدأ من ${upcoming.effectiveDate ?? ''}',
                                    style: textTheme.titleSmall?.copyWith(
                                      color: colorScheme.onPrimaryContainer,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          for (final weekday in rule.weekdays)
                            Padding(
                              padding: const EdgeInsetsDirectional.only(
                                top: 12,
                              ),
                              child: Card.outlined(
                                key: ServantOwnRuleScreenKeys.weekdayCardFor(
                                  weekday.weekday,
                                ),
                                child: Padding(
                                  padding: const EdgeInsetsDirectional.only(
                                    start: 14,
                                    top: 12,
                                    end: 14,
                                    bottom: 8,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    spacing: 6,
                                    children: [
                                      Text(
                                        NotebookItemCatalog.weekdayLabel(
                                          weekday.weekday,
                                        ),
                                        style: textTheme.titleSmall,
                                      ),
                                      for (final item in weekday.items)
                                        Row(
                                          spacing: 10,
                                          children: [
                                            Icon(
                                              NotebookItemCatalog.iconFor(
                                                item.key,
                                              ),
                                              size: 20,
                                              color:
                                                  colorScheme.onSurfaceVariant,
                                            ),
                                            Expanded(
                                              child: Text(
                                                NotebookItemCatalog.labelFor(
                                                  item.key,
                                                ),
                                                style: textTheme.bodyMedium,
                                              ),
                                            ),
                                            Text(
                                              item.type == 'check'
                                                  ? 'علامة'
                                                  : 'الهدف: ${item.target}',
                                              style: textTheme.labelMedium
                                                  ?.copyWith(
                                                    color: colorScheme
                                                        .onSurfaceVariant,
                                                  ),
                                            ),
                                          ],
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
            );
          },
        ),
      ),
    );
  }

  /// Who set [rule]. The own-profile route names no one (`set_by` holds a
  /// Core `account_id` only), so a personal rule shows as «شخصي».
  String _setByLabel(RuleView rule) => switch (rule) {
    RuleView(:final setByName?) => 'حدده: $setByName',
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
  static const Key upcomingBanner = ValueKey(
    (ServantOwnRuleScreenKeys, #upcomingBanner),
  );
  static const Key setBy = ValueKey((ServantOwnRuleScreenKeys, #setBy));

  static Key weekdayCardFor(int weekday) =>
      ValueKey((ServantOwnRuleScreenKeys, #weekdayCardFor, weekday));
}
