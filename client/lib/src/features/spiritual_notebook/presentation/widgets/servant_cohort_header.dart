import 'package:church_admin/church_admin.dart';
import 'package:intl/intl.dart';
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

    final rules = switch ((onOpenRules, cohort.kind.rulesLabel)) {
      (final openRules?, final rulesLabel?) => (openRules, rulesLabel),
      _ => null,
    };

    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 8,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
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
                  if (memberCount case final count?) _membersCounted(count),
                ].join('، '),
                key: ServantCohortHeaderKeys.kindLine,
                style: textTheme.bodyMedium?.copyWith(
                  color: ColorScheme.of(context).onSurfaceVariant,
                ),
              ),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (rules case (final openRules, final rulesLabel))
                OutlinedButton.icon(
                  key: ServantCohortHeaderKeys.rulesButton,
                  onPressed: openRules,
                  icon: const Icon(Symbols.rule, size: 18),
                  label: Text(rulesLabel),
                ),
              if (onPickCohort case final pickCohort?)
                FilledButton.tonalIcon(
                  key: ServantCohortHeaderKeys.cohortSwitcher,
                  onPressed: pickCohort,
                  icon: const Icon(Symbols.swap_horiz, size: 18),
                  label: const Text('تغيير'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  String _membersCounted(int count) {
    final digits = count.inArabicDigits;

    return Intl.plural(
      count,
      one: '$digits مخدوم',
      two: '$digits مخدومين',
      few: '$digits مخدومين',
      other: '$digits مخدوم',
      locale: 'ar_EG',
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
