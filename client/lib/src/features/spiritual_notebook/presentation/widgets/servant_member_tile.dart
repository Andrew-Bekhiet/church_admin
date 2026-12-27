import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_member_summary.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/tree_thirst_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/theme/spiritual_notebook_colors.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/cohort_member_tree_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/resolved_person_info_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_member_tree_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_seven_day_strip.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// A cohort member's row: his name, his tree and his last seven days.
class ServantMemberTile extends StatelessWidget {
  final CohortMemberSummary member;
  final ResolvedPersonInfo person;

  /// How long his tree has been thirsty, in words; null while watered.
  final String? thirstyFor;
  final VoidCallback onTap;

  const ServantMemberTile({
    required this.member,
    required this.person,
    required this.onTap,
    this.thirstyFor,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);
    final colorScheme = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);
    final notebookColors = SpiritualNotebookColors.of(context);
    final dotColor = notebookColors.statusDotColor(member);
    final subtitle = _statusSubtitle();

    return Semantics(
      container: true,
      button: true,
      label: texts.notebookClass.memberTile.semantics(
        name: person.displayName,
        status: subtitle,
      ),
      hint: texts.notebookClass.memberTile.openHint,
      child: InkWell(
        key: ServantMemberTileKeys.selfFor(member.personRef),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            child: Row(
              spacing: 12,
              children: [
                ExcludeSemantics(
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: colorScheme.primaryContainer,
                        foregroundColor: colorScheme.onPrimaryContainer,
                        child: Text(
                          person.initialIn(texts),
                          style: textTheme.titleMedium?.copyWith(
                            color: colorScheme.onPrimaryContainer,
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
                            border: Border.all(
                              color: colorScheme.surface,
                              width: 2,
                            ),
                          ),
                          child: const SizedBox(width: 12, height: 12),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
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
                        subtitle,
                        style: textTheme.bodySmall?.copyWith(
                          color: member.needsEncouragement
                              ? notebookColors.warning
                              : colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (member.tree case final tree? when member.linked)
                        ServantMemberTreeState(
                          key: ServantMemberTileKeys.treeFor(member.personRef),
                          stage: tree.stage,
                          thirstState: member.treeThirstState,
                          shapeLabel: tree.shapeIn(texts),
                          thirstyFor: thirstyFor,
                        ),
                      if (member.lastDays.isNotEmpty)
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: ServantSevenDayStrip(
                            key: ServantMemberTileKeys.lastDaysFor(
                              member.personRef,
                            ),
                            days: member.lastDays,
                          ),
                        ),
                    ],
                  ),
                ),
                ExcludeSemantics(
                  child: Icon(
                    Symbols.chevron_forward,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _statusSubtitle() {
    if (!member.linked) return t.notebookClass.memberTile.notLinked;
    if (member.treeThirstState == TreeThirstState.lastDay) {
      return t.notebookClass.memberTile.lastDay(
        streak: member.streak,
      );
    }
    if (member.needsEncouragement) {
      return t.notebookClass.memberTile.needsEncouragement(
        days: member.completeDaysLast7,
      );
    }

    return t.notebookClass.memberTile.status(
      days: member.completeDaysLast7,
      level: member.level,
      streak: member.streak,
    );
  }
}

abstract final class ServantMemberTileKeys extends WidgetKeys {
  static Key selfFor(String personRef) =>
      ValueKey((ServantMemberTileKeys, #selfFor, personRef));
  static Key treeFor(String personRef) =>
      ValueKey((ServantMemberTileKeys, #treeFor, personRef));
  static Key lastDaysFor(String personRef) =>
      ValueKey((ServantMemberTileKeys, #lastDaysFor, personRef));
}
