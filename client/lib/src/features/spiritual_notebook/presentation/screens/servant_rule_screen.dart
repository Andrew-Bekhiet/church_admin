import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class ServantRuleScreen extends StatefulWidget {
  final ResolvedPersonInfo person;

  const ServantRuleScreen({required this.person, super.key});

  @override
  State<ServantRuleScreen> createState() => _ServantRuleScreenState();
}

class _ServantRuleScreenState extends State<ServantRuleScreen> {
  late final ServantRuleCubit _cubit = ServantRuleCubit(
    supervisionApi: globalProviderContainer.read(coreSupervisionApiProvider),
  );

  bool _isDialogOpen = false;

  @override
  void initState() {
    super.initState();
    unawaited(_cubit.loadRule(widget.person.personRef));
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
        appBar: AppBar(
          title: Text('قانون ${widget.person.firstName}'),
          actions: [
            IconButton(
              tooltip: 'تعديل المستوى',
              icon: const Icon(Symbols.stairs),
              onPressed: () => _openLevelDialog(context),
            ),
          ],
        ),
        body: BlocBuilder<ServantRuleCubit, ServantRuleState>(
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
                      title: 'تعذر تحميل القانون',
                      subtitle: state.errorMessage ?? 'جرّب تاني.',
                      actionLabel: 'إعادة المحاولة',
                      onAction: () =>
                          unawaited(_cubit.loadRule(widget.person.personRef)),
                    )
                  : ListView(
                      key: ValueKey(
                        'rule_${rule.source}_${rule.effectiveDate}',
                      ),
                      padding: const EdgeInsetsDirectional.only(
                        start: 16,
                        top: 12,
                        end: 16,
                        bottom: 24,
                      ),
                      children: [
                        Card.outlined(
                          child: ListTile(
                            leading: const Icon(Symbols.assignment),
                            title: Text(
                              rule.source == 'personal'
                                  ? 'قانون شخصي'
                                  : 'قانون المرحلة الافتراضي',
                            ),
                            subtitle: Text(
                              [
                                if (rule.setByName != null)
                                  'حدده: ${rule.setByName}',
                                if (rule.effectiveDate != null)
                                  'من يوم: ${rule.effectiveDate}',
                              ].join(' · '),
                            ),
                          ),
                        ),
                        if (rule.upcoming case final upcoming?) ...[
                          const SizedBox(height: 8),
                          Card.filled(
                            color: colorScheme.primaryContainer,
                            child: ListTile(
                              leading: Icon(
                                Symbols.event,
                                color: colorScheme.onPrimaryContainer,
                              ),
                              title: Text(
                                'قانون جديد يبدأ من ${upcoming.effectiveDate ?? ''}',
                                style: textTheme.bodyLarge?.copyWith(
                                  color: colorScheme.onPrimaryContainer,
                                ),
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        if (state.canEdit)
                          ServantRuleEditor(
                            rule: rule,
                            isSaving: state.isSaving,
                            onSave: (effectiveDate, weekdays) => unawaited(
                              _saveRule(
                                context,
                                effectiveDate: effectiveDate,
                                weekdays: weekdays,
                              ),
                            ),
                          )
                        else
                          for (final weekday in rule.weekdays) ...[
                            Padding(
                              padding: const EdgeInsetsDirectional.only(
                                top: 8,
                                bottom: 4,
                              ),
                              child: Text(
                                NotebookItemCatalog.weekdayLabel(
                                  weekday.weekday,
                                ),
                                style: textTheme.titleSmall,
                              ),
                            ),
                            Card.outlined(
                              child: Column(
                                children: [
                                  for (
                                    int i = 0;
                                    i < weekday.items.length;
                                    i++
                                  ) ...[
                                    if (i > 0) const Divider(height: 1),
                                    ListTile(
                                      leading: Icon(
                                        NotebookItemCatalog.iconFor(
                                          weekday.items[i].key,
                                        ),
                                      ),
                                      title: Text(
                                        NotebookItemCatalog.labelFor(
                                          weekday.items[i].key,
                                        ),
                                      ),
                                      trailing: Text(
                                        weekday.items[i].type == 'check'
                                            ? 'علامة'
                                            : 'الهدف: ${weekday.items[i].target}',
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                      ],
                    ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _saveRule(
    BuildContext context, {
    required String effectiveDate,
    required List<RuleWeekday> weekdays,
  }) async {
    final error = await _cubit.saveRule(
      personRef: widget.person.personRef,
      effectiveDate: effectiveDate,
      weekdays: weekdays,
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error ?? 'تم حفظ القانون الروحي بنجاح')),
    );
  }

  Future<void> _openLevelDialog(BuildContext context) async {
    if (_isDialogOpen) return;
    _isDialogOpen = true;
    final ({int level, int part})? selected;
    try {
      int level = 1;
      int part = 1;

      selected = await showDialog<({int level, int part})>(
        context: context,
        builder: (context) => StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: const Text('تعديل المستوى'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 12,
              children: [
                DropdownButtonFormField<int>(
                  initialValue: level,
                  decoration: const InputDecoration(
                    labelText: 'المستوى (١ - ٨)',
                  ),
                  items: [
                    for (int i = 1; i <= 8; i++)
                      DropdownMenuItem(value: i, child: Text('المستوى $i')),
                  ],
                  onChanged: (v) {
                    if (v != null) setDialogState(() => level = v);
                  },
                ),
                DropdownButtonFormField<int>(
                  initialValue: part,
                  decoration: const InputDecoration(labelText: 'الجزء (١ - ٣)'),
                  items: [
                    for (int i = 1; i <= 3; i++)
                      DropdownMenuItem(value: i, child: Text('الجزء $i')),
                  ],
                  onChanged: (v) {
                    if (v != null) setDialogState(() => part = v);
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('إلغاء'),
              ),
              FilledButton(
                onPressed: () =>
                    Navigator.of(context).pop((level: level, part: part)),
                child: const Text('حفظ'),
              ),
            ],
          ),
        ),
      );
    } finally {
      _isDialogOpen = false;
    }

    if (selected == null || !context.mounted) return;
    final error = await _cubit.updateLevel(
      personRef: widget.person.personRef,
      level: selected.level,
      part: selected.part,
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error ?? 'تم تحديث المستوى ويبدأ من الغد')),
    );
  }

  @override
  void dispose() {
    unawaited(_cubit.close());

    super.dispose();
  }
}
