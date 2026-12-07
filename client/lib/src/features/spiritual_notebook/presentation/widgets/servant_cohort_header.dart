import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// «فصلي» or «متابعة الخدام» with the cohort's name and size, and the
/// buttons to switch cohort and open the notifications.
class ServantCohortHeader extends StatelessWidget {
  final CoreCohort cohort;
  final int memberCount;

  /// Null when the servant follows one cohort only.
  final VoidCallback? onPickCohort;
  final VoidCallback? onOpenNotifications;

  const ServantCohortHeader({
    required this.cohort,
    required this.memberCount,
    this.onPickCohort,
    this.onOpenNotifications,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final (title, memberNoun) = cohort.isServantsCohort
        ? ('متابعة الخدام', 'خادم')
        : ('فصلي', 'مخدوم');

    return Row(
      spacing: 12,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(
                title,
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${cohort.name} · $memberCount $memberNoun',
                style: textTheme.bodyMedium?.copyWith(
                  color: ColorScheme.of(context).onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        if (onPickCohort case final pickCohort?)
          FilledButton.tonalIcon(
            key: ServantCohortContentKeys.cohortSwitcher,
            onPressed: pickCohort,
            icon: const Icon(Symbols.swap_horiz, size: 18),
            label: const Text('تغيير'),
          ),
        if (onOpenNotifications case final openNotifications?)
          IconButton.filledTonal(
            key: ServantCohortContentKeys.notificationsButton,
            tooltip: 'الإشعارات',
            onPressed: openNotifications,
            icon: const Icon(Symbols.notifications),
          ),
      ],
    );
  }
}
