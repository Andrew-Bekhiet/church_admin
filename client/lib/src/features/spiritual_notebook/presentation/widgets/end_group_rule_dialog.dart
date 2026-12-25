import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class EndGroupRuleDialog extends StatefulWidget {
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

  const EndGroupRuleDialog({
    required this.rule,
    required this.today,
    super.key,
  });

  @override
  State<EndGroupRuleDialog> createState() => _EndGroupRuleDialogState();
}

class _EndGroupRuleDialogState extends State<EndGroupRuleDialog> {
  CairoDay? _lastDay;

  /// The earliest last day the Core takes: today, or the rule's first day
  /// when it starts later.
  CairoDay get _firstDay =>
      switch (CairoDay.tryParseWire(widget.rule.startsOn)) {
        final start? when start.daysSince(widget.today) > 0 => start,
        _ => widget.today,
      };

  @override
  Widget build(BuildContext context) {
    final lastDay = _lastDay;
    final startsLater =
        widget.rule.statusOn(widget.today) == GroupRuleStatus.upcoming;
    final cancel = TextButton(
      key: EndGroupRuleDialogKeys.cancel,
      onPressed: () => context.popIfCurrent(null),
      child: const Text('إلغاء'),
    );

    if (lastDay != null) {
      return AlertDialog(
        scrollable: true,
        title: Text('تنهي ${widget.rule.title}؟'),
        content: Text(
          widget.rule.endInWords(lastDay, today: widget.today),
          key: EndGroupRuleDialogKeys.whatHappens,
        ),
        actions: [
          cancel,
          FilledButton(
            key: EndGroupRuleDialogKeys.confirm,
            onPressed: () => context.popIfCurrent(lastDay),
            child: const Text('أنهيه'),
          ),
        ],
      );
    }

    return AlertDialog(
      scrollable: true,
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
              onTap: () => setState(() => _lastDay = widget.today),
            ),
          ListTile(
            key: EndGroupRuleDialogKeys.otherDay,
            leading: const Icon(Symbols.calendar_month),
            title: const Text('اختار آخر يوم'),
            onTap: _pickDay,
          ),
        ],
      ),
      actions: [cancel],
    );
  }

  Future<void> _pickDay() async {
    if (!(ModalRoute.isCurrentOf(context) ?? false)) return;
    final first = _firstDay;
    final picked = await CairoDayPicker.show(
      context,
      first: first,
      initial: first,
      last: switch (CairoDay.tryParseWire(widget.rule.endsOn)) {
        final end? when end.daysSince(first) >= 0 => end,
        _ => null,
      },
    );
    if (picked != null && mounted) setState(() => _lastDay = picked);
  }
}

abstract final class EndGroupRuleDialogKeys extends WidgetKeys {
  static const Key today = ValueKey((EndGroupRuleDialogKeys, #today));
  static const Key otherDay = ValueKey((EndGroupRuleDialogKeys, #otherDay));
  static const Key whatHappens = ValueKey(
    (EndGroupRuleDialogKeys, #whatHappens),
  );
  static const Key confirm = ValueKey((EndGroupRuleDialogKeys, #confirm));
  static const Key cancel = ValueKey((EndGroupRuleDialogKeys, #cancel));
}
