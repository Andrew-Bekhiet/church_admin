import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// Asks for the last day of a class's or service's rule: today, or a day
/// picked from today on (from its first day when it has not started).
class EndGroupRuleDialog extends StatelessWidget {
  /// How far ahead an open rule's last day may be picked.
  static const int _horizonDays = 730;

  static Future<CairoDay?> show(
    BuildContext context, {
    required GroupRule rule,
    required CairoDay today,
  }) => showDialog<CairoDay>(
    context: context,
    builder: (context) => EndGroupRuleDialog(rule: rule, today: today),
  );

  final GroupRule rule;
  final CairoDay today;

  /// The earliest last day the Core takes: today, or the rule's first day
  /// when it starts later.
  CairoDay get _firstDay => switch (CairoDay.tryParseWire(rule.startsOn)) {
    final start? when start.daysSince(today) > 0 => start,
    _ => today,
  };

  const EndGroupRuleDialog({
    required this.rule,
    required this.today,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final startsLater = rule.statusOn(today) == GroupRuleStatus.upcoming;

    return AlertDialog(
      title: const Text('إنهاء القانون'),
      contentPadding: const EdgeInsetsDirectional.only(top: 16, bottom: 8),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!startsLater)
            ListTile(
              key: EndGroupRuleDialogKeys.today,
              leading: const Icon(Symbols.today),
              title: const Text('النهارده آخر يوم'),
              onTap: () => Navigator.of(context).pop(today),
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
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('إلغاء'),
        ),
      ],
    );
  }

  Future<void> _pickDay(BuildContext context) async {
    final first = _firstDay;
    final last = switch (CairoDay.tryParseWire(rule.endsOn)) {
      final end? when end.daysSince(first) >= 0 => end,
      _ => first.plusDays(_horizonDays),
    };
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(first.year, first.month, first.day),
      firstDate: DateTime(first.year, first.month, first.day),
      lastDate: DateTime(last.year, last.month, last.day),
    );
    if (picked == null || !context.mounted) return;
    Navigator.of(
      context,
    ).pop(CairoDay(year: picked.year, month: picked.month, day: picked.day));
  }
}

abstract final class EndGroupRuleDialogKeys extends WidgetKeys {
  static const Key today = ValueKey((EndGroupRuleDialogKeys, #today));
  static const Key otherDay = ValueKey((EndGroupRuleDialogKeys, #otherDay));
  static const Key cancel = ValueKey((EndGroupRuleDialogKeys, #cancel));
}
