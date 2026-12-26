import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// Asks for the last day of a class's or service's rule: today, or a day
/// picked from today on (from its first day when it has not started).
class EndGroupRuleDialog extends StatelessWidget {
  static Future<CairoDay?> show(
    BuildContext context, {
    required GroupRule rule,
  }) => showDialog<CairoDay>(
    context: context,
    builder: (context) => EndGroupRuleDialog(rule: rule),
  );

  final GroupRule rule;

  /// The earliest last day the Core takes: today, or the rule's first day
  /// when it starts later.
  CairoDay get _firstDay {
    final today = CairoDay.today();

    return switch (CairoDay.tryParseWire(rule.startsOn)) {
      final start? when start.daysSince(today) > 0 => start,
      _ => today,
    };
  }

  const EndGroupRuleDialog({required this.rule, super.key});

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: const Text('إنهاء القانون'),
    contentPadding: const EdgeInsetsDirectional.only(top: 16, bottom: 8),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (rule.statusOn(CairoDay.today()) != GroupRuleStatus.upcoming)
          ListTile(
            key: EndGroupRuleDialogKeys.today,
            leading: const Icon(Symbols.today),
            title: const Text('النهارده آخر يوم'),
            onTap: () => context.popIfCurrent(CairoDay.today()),
          ),
        ListTile(
          key: EndGroupRuleDialogKeys.otherDay,
          leading: const Icon(Symbols.calendar_month),
          title: const Text('اختار آخر يوم'),
          onTap: () => _pickDay(context),
        ),
      ],
    ),
    actions: [
      TextButton(
        key: EndGroupRuleDialogKeys.cancel,
        onPressed: () => context.popIfCurrent(null),
        child: const Text('إلغاء'),
      ),
    ],
  );

  Future<void> _pickDay(BuildContext context) async {
    if (!context.isCurrentRoute) return;
    final first = _firstDay;
    final picked = await CairoDayPicker.show(
      context,
      first: first,
      initial: first,
      last: switch (CairoDay.tryParseWire(rule.endsOn)) {
        final end? when end.daysSince(first) >= 0 => end,
        _ => null,
      },
    );
    if (picked != null && context.mounted) context.popIfCurrent(picked);
  }
}

abstract final class EndGroupRuleDialogKeys extends WidgetKeys {
  static const Key today = ValueKey((EndGroupRuleDialogKeys, #today));
  static const Key otherDay = ValueKey((EndGroupRuleDialogKeys, #otherDay));
  static const Key cancel = ValueKey((EndGroupRuleDialogKeys, #cancel));
}
