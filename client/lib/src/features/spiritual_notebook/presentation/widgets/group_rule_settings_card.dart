import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_draft.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/group_rule_draft_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/announced_error_text.dart';
import 'package:material_ui/material_ui.dart';

class GroupRuleSettingsCard extends StatelessWidget {
  final String title;
  final GroupRuleDraft draft;

  /// None while a save is on its way.
  final VoidCallback? onChange;
  final String? error;
  final Key? problemKey;

  const GroupRuleSettingsCard({
    required this.title,
    required this.draft,
    required this.onChange,
    this.error,
    this.problemKey,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);
    final muted = textTheme.bodyMedium?.copyWith(
      color: colorScheme.onSurfaceVariant,
    );

    return Card.outlined(
      margin: EdgeInsets.zero,
      color: colorScheme.surfaceContainerLowest,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onChange,
        // «تغيير» is the one control a screen reader is told of.
        excludeFromSemantics: true,
        child: Padding(
          padding: const EdgeInsetsDirectional.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 4,
            children: [
              Row(
                spacing: 8,
                children: [
                  Expanded(
                    child: Text(
                      title,
                      key: GroupRuleSettingsCardKeys.title,
                      style: textTheme.titleMedium?.copyWith(
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  TextButton(
                    key: GroupRuleSettingsCardKeys.change,
                    style: TextButton.styleFrom(
                      foregroundColor: colorScheme.onSurface,
                    ),
                    onPressed: onChange,
                    child: Text(
                      Translations.of(context).notebook.actions.change,
                    ),
                  ),
                ],
              ),
              Text(
                draft.kindAndAudiencesInWords,
                key: GroupRuleSettingsCardKeys.kind,
                style: muted,
              ),
              Text(
                draft.datesInWords,
                key: GroupRuleSettingsCardKeys.dates,
                style: muted,
              ),
              if (error case final error?)
                AnnouncedErrorText(
                  error,
                  key: problemKey,
                  textKey: GroupRuleSettingsCardKeys.error,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

abstract final class GroupRuleSettingsCardKeys extends WidgetKeys {
  static const Key title = ValueKey((GroupRuleSettingsCardKeys, #title));
  static const Key kind = ValueKey((GroupRuleSettingsCardKeys, #kind));
  static const Key dates = ValueKey((GroupRuleSettingsCardKeys, #dates));
  static const Key change = ValueKey((GroupRuleSettingsCardKeys, #change));
  static const Key error = ValueKey((GroupRuleSettingsCardKeys, #error));
}
