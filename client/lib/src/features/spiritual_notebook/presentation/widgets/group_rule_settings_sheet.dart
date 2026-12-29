import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/current_route.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_audience.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_draft.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_mode.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/theme/spiritual_notebook_colors.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/cairo_day_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/cairo_day_picker.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/group_audiences_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/announced_error_text.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/notebook_choice_chip.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_start_chips.dart';
import 'package:material_ui/material_ui.dart';

/// Each choice takes effect at once; there is nothing to confirm or cancel.
class GroupRuleSettingsSheet extends StatelessWidget {
  final GroupRuleDraft draft;
  final ValueChanged<GroupRuleMode> onModeChosen;
  final ValueChanged<GroupAudience> onAudienceToggled;
  final ValueChanged<CairoDay> onStartChosen;

  /// Null leaves the rule open.
  final ValueChanged<CairoDay?> onEndChosen;
  final String? error;

  const GroupRuleSettingsSheet({
    required this.draft,
    required this.onModeChosen,
    required this.onAudienceToggled,
    required this.onStartChosen,
    required this.onEndChosen,
    this.error,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);
    final endsOn = draft.endsOn;

    return SingleChildScrollView(
      padding: EdgeInsetsDirectional.only(
        start: 20,
        end: 20,
        bottom: 24 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(
            texts.notebookRules.groupRuleEditor.kind,
            style: textTheme.titleSmall,
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final mode in GroupRuleMode.values)
                NotebookChoiceChip(
                  key: GroupRuleSettingsSheetKeys.modeFor(mode),
                  label: texts.notebookRules.groupRuleEditor.modeChoice(
                    mode: mode,
                  ),
                  isSelected: draft.mode == mode,
                  onSelected: (_) => onModeChosen(mode),
                ),
            ],
          ),
          Text(
            texts.notebookRules.groupRuleEditor.modeEffect(mode: draft.mode),
            style: textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          Text(
            texts.notebookRules.groupRuleEditor.audienceTitle,
            style: textTheme.titleSmall,
          ),
          if (draft.canChooseAudience)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final audience in GroupAudience.values)
                  NotebookChoiceChip(
                    key: GroupRuleSettingsSheetKeys.audienceFor(audience),
                    label: texts.notebookRules.groupRuleEditor.audience(
                      audience: audience,
                    ),
                    isSelected: draft.audiences.contains(audience),
                    onSelected: (_) => onAudienceToggled(audience),
                  ),
              ],
            )
          else
            Text(
              draft.audiences.inWords ?? '',
              key: GroupRuleSettingsSheetKeys.fixedAudiences,
              style: textTheme.bodyLarge,
            ),
          Text(
            texts.notebookRules.groupRuleEditor.startsFrom,
            style: textTheme.titleSmall,
          ),
          RuleStartChips(
            today: draft.today,
            startsOn: draft.startsOn,
            earliest: draft.earliestStart,
            onChosen: onStartChosen,
          ),
          Text(
            texts.notebookRules.groupRuleEditor.endsOn,
            style: textTheme.titleSmall,
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              NotebookChoiceChip(
                key: GroupRuleSettingsSheetKeys.endOpen,
                label: texts.notebookRules.groupRuleEditor.endOpen,
                isSelected: endsOn == null,
                onSelected: (_) => onEndChosen(null),
              ),
              NotebookChoiceChip(
                key: GroupRuleSettingsSheetKeys.endOnDay,
                label:
                    endsOn?.dayInWordsFrom(draft.today) ??
                    texts.notebookRules.groupRuleEditor.otherDay,
                isSelected: endsOn != null,
                onSelected: (_) => unawaited(_pickEnd(context)),
              ),
            ],
          ),
          if (error case final error?)
            AnnouncedErrorText(
              error,
              textKey: GroupRuleSettingsSheetKeys.error,
            ),
          FilledButton(
            key: GroupRuleSettingsSheetKeys.done,
            style: SpiritualNotebookColors.of(context).submitButtonStyle,
            onPressed: () => context.popIfCurrent(),
            child: Text(texts.notebook.actions.done),
          ),
        ],
      ),
    );
  }

  Future<void> _pickEnd(BuildContext context) async {
    if (!context.isCurrentRoute) return;
    final day = await CairoDayPicker.show(
      context,
      first: draft.startsOn,
      initial: draft.endsOn ?? draft.startsOn,
    );
    if (day != null) onEndChosen(day);
  }
}

abstract final class GroupRuleSettingsSheetKeys extends WidgetKeys {
  static const Key endOpen = ValueKey((GroupRuleSettingsSheetKeys, #endOpen));
  static const Key endOnDay = ValueKey((GroupRuleSettingsSheetKeys, #endOnDay));
  static const Key error = ValueKey((GroupRuleSettingsSheetKeys, #error));
  static const Key done = ValueKey((GroupRuleSettingsSheetKeys, #done));
  static const Key fixedAudiences = ValueKey(
    (GroupRuleSettingsSheetKeys, #fixedAudiences),
  );

  static Key modeFor(GroupRuleMode mode) =>
      ValueKey((GroupRuleSettingsSheetKeys, #modeFor, mode));
  static Key audienceFor(GroupAudience audience) =>
      ValueKey((GroupRuleSettingsSheetKeys, #audienceFor, audience));
}
