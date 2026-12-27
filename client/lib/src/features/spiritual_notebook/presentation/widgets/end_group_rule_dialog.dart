import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/current_route.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_status.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/cairo_day_picker.dart';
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
    builder: (_) => EndGroupRuleDialog(rule: rule),
  );

  final GroupRule rule;

  const EndGroupRuleDialog({required this.rule, super.key});

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);

    return AlertDialog(
      scrollable: true,
      title: Text(texts.notebookRules.endDialog.title),
      contentPadding: const EdgeInsetsDirectional.only(top: 16, bottom: 8),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (rule.statusOn(CairoDay.today()) != GroupRuleStatus.upcoming)
            ListTile(
              key: EndGroupRuleDialogKeys.today,
              leading: const Icon(Symbols.today),
              title: Text(texts.notebookRules.endDialog.today),
              onTap: () => context.popIfCurrent(CairoDay.today()),
            ),
          ListTile(
            key: EndGroupRuleDialogKeys.otherDay,
            leading: const Icon(Symbols.calendar_month),
            title: Text(texts.notebookRules.endDialog.otherDay),
            onTap: () => _pickDay(context),
          ),
        ],
      ),
      actions: [
        TextButton(
          key: EndGroupRuleDialogKeys.cancel,
          onPressed: () => context.popIfCurrent(),
          child: Text(texts.notebook.actions.cancel),
        ),
      ],
    );
  }

  Future<void> _pickDay(BuildContext context) async {
    if (!context.isCurrentRoute) return;
    final today = CairoDay.today();
    final first = rule.earliestLastDayOn(today);
    // The rule is over: whoever opened this says so.
    if (first == null) return context.popIfCurrent(today);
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
