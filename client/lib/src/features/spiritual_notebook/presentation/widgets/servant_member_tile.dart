import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class ServantMemberTile extends StatelessWidget {
  final CohortMemberSummary member;
  final ResolvedPersonInfo person;
  final VoidCallback onTap;

  const ServantMemberTile({
    required this.member,
    required this.person,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);
    final dotColor = ServantThemeColors.statusDotColor(member);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        child: Row(
          spacing: 12,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: colorScheme.primaryContainer,
                  foregroundColor: colorScheme.onPrimaryContainer,
                  child: Text(
                    person.initial,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                PositionedDirectional(
                  bottom: -1,
                  end: -1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: dotColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: colorScheme.surface, width: 2),
                    ),
                    child: const SizedBox(width: 12, height: 12),
                  ),
                ),
              ],
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    person.displayName,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    _statusSubtitle(),
                    style: textTheme.bodySmall?.copyWith(
                      color: member.needsEncouragement
                          ? ServantThemeColors.warning
                          : colorScheme.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Icon(Symbols.chevron_left, color: colorScheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }

  String _statusSubtitle() {
    if (!member.linked) return 'لسه مفعّلش الأبلكيشن';
    if (member.treeThirstState == TreeThirstState.lastDay) {
      return 'النهارده آخر يوم لشجرته · سلسلة ${member.streak}';
    }
    if (member.needsEncouragement) {
      return 'محتاج تشجيع · ${member.completeDays7d} من ٧ أيام';
    }

    return '${member.completeDays7d} من ٧ أيام · المستوى ${member.level} · سلسلة ${member.streak}';
  }
}
