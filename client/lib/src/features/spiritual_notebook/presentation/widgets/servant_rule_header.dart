import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/left_to_right_text.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/item_source_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_view_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_tag.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/first_letter.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class ServantRuleHeader extends StatelessWidget {
  static String get _nameless => t.notebookClass.person.unknownInitial;

  /// Whose rule it is.
  final String displayName;
  final RuleView rule;

  /// The cohorts the app holds: they say whether the cohort a rule comes
  /// from is a class or a service.
  final List<CoreCohort> knownCohorts;

  /// Whether it is the servant's own rule, «قانوني», not a member's.
  final bool ownRule;

  const ServantRuleHeader({
    required this.displayName,
    required this.rule,
    required this.ownRule,
    this.knownCohorts = const [],
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);

    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);
    final setter = ownRule ? rule.setterName : null;
    final detail = setter == null
        ? rule.setByIn(texts, ownRule: ownRule)
        : rule.sinceIn(texts);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Card.outlined(
          margin: EdgeInsets.zero,
          color: colorScheme.surfaceContainerLowest,
          child: Padding(
            padding: const EdgeInsetsDirectional.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                ExcludeSemantics(
                  child: CircleAvatar(
                    key: ServantRuleHeaderKeys.avatar,
                    backgroundColor: colorScheme.primaryContainer,
                    foregroundColor: colorScheme.onPrimaryContainer,
                    child: Text(
                      (setter ?? displayName).firstLetter ?? _nameless,
                      key: ServantRuleHeaderKeys.letter,
                      style: textTheme.titleMedium?.copyWith(
                        color: colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      Text(
                        setter == null
                            ? displayName
                            : texts.notebookRules.header.yoursFrom(
                                setter: setter,
                              ),
                        key: ServantRuleHeaderKeys.heading,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (detail != null && detail.isNotEmpty)
                        Text(
                          detail,
                          key: ServantRuleHeaderKeys.setBy,
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      RuleTag(
                        key: ServantRuleHeaderKeys.sourceTag,
                        label:
                            rule.fullRuleSource?.originIn(
                              texts,
                              known: knownCohorts,
                            ) ??
                            texts.notebookRules.source(source: rule.source),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (rule.upcoming case final upcoming?)
          Card.filled(
            key: ServantRuleHeaderKeys.upcomingBanner,
            margin: EdgeInsets.zero,
            color: colorScheme.primaryContainer,
            child: ListTile(
              leading: Icon(
                Symbols.event,
                color: colorScheme.onPrimaryContainer,
              ),
              title: Text(
                texts.notebookRules.header.upcomingFrom(
                  date: upcoming.effectiveDate?.leftToRightDate ?? '',
                ),
                key: ServantRuleHeaderKeys.upcomingStart,
                style: textTheme.titleSmall?.copyWith(
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

abstract final class ServantRuleHeaderKeys extends WidgetKeys {
  static const Key heading = ValueKey((ServantRuleHeaderKeys, #heading));
  static const Key avatar = ValueKey((ServantRuleHeaderKeys, #avatar));
  static const Key letter = ValueKey((ServantRuleHeaderKeys, #letter));
  static const Key sourceTag = ValueKey((ServantRuleHeaderKeys, #sourceTag));
  static const Key setBy = ValueKey((ServantRuleHeaderKeys, #setBy));
  static const Key upcomingBanner = ValueKey(
    (ServantRuleHeaderKeys, #upcomingBanner),
  );
  static const Key upcomingStart = ValueKey(
    (ServantRuleHeaderKeys, #upcomingStart),
  );
}
