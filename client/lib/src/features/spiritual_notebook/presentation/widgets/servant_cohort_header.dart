import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// The cohort «فصلي» shows: its name, what kind it is and how many members
/// it has, the button to its rules («قانون الفصل») and the button to switch
/// to another.
class ServantCohortHeader extends StatelessWidget {
  final CoreCohort cohort;

  /// How many members the Core follows in [cohort]; null until known.
  final int? memberCount;

  /// Null when the servant follows one cohort only.
  final VoidCallback? onPickCohort;

  /// Opens the cohort's rules; null while group rules are off. A group has
  /// no rule of its own and no button.
  final VoidCallback? onOpenRules;

  const ServantCohortHeader({
    required this.cohort,
    this.memberCount,
    this.onPickCohort,
    this.onOpenRules,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);

    return Row(
      spacing: 12,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(
                cohort.name,
                key: ServantCohortHeaderKeys.name,
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                [
                  cohort.kind.label,
                  if (memberCount case final count?)
                    '${count.inArabicDigits} مخدوم',
                ].join('، '),
                key: ServantCohortHeaderKeys.kindLine,
                style: textTheme.bodyMedium?.copyWith(
                  color: ColorScheme.of(context).onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        // Beside «تغيير» the label leaves the name no room on a phone: the
        // button then keeps its icon and says its label as a tooltip.
        if ((onOpenRules, cohort.kind.rulesLabel, onPickCohort) case (
          final openRules?,
          final rulesLabel?,
          null,
        ))
          TextButton.icon(
            key: ServantCohortHeaderKeys.rulesButton,
            onPressed: openRules,
            icon: const Icon(Symbols.rule, size: 18),
            label: Text(rulesLabel),
          )
        else if ((onOpenRules, cohort.kind.rulesLabel) case (
          final openRules?,
          final rulesLabel?,
        ))
          IconButton(
            key: ServantCohortHeaderKeys.rulesButton,
            tooltip: rulesLabel,
            onPressed: openRules,
            icon: const Icon(Symbols.rule),
          ),
        if (onPickCohort case final pickCohort?)
          FilledButton.tonalIcon(
            key: ServantCohortHeaderKeys.cohortSwitcher,
            onPressed: pickCohort,
            icon: const Icon(Symbols.swap_horiz, size: 18),
            label: const Text('تغيير'),
          ),
      ],
    );
  }
}

abstract final class ServantCohortHeaderKeys extends WidgetKeys {
  static const Key name = ValueKey((ServantCohortHeaderKeys, #name));
  static const Key kindLine = ValueKey((ServantCohortHeaderKeys, #kindLine));
  static const Key cohortSwitcher = ValueKey(
    (ServantCohortHeaderKeys, #cohortSwitcher),
  );
  static const Key rulesButton = ValueKey(
    (ServantCohortHeaderKeys, #rulesButton),
  );
}
