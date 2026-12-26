import 'dart:async';

import 'package:church_admin/church_admin.dart';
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
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);
    final endsOn = draft.endsOn;
    final canChooseAudience = switch (draft) {
      NewGroupRuleDraft(:final canChooseAudience) => canChooseAudience,
      EditedGroupRuleDraft() => false,
    };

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
          Text('النوع', style: textTheme.titleSmall),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final mode in GroupRuleMode.values)
                NotebookChoiceChip(
                  key: GroupRuleSettingsSheetKeys.modeFor(mode),
                  label: mode.choiceLabel,
                  isSelected: draft.mode == mode,
                  onSelected: (_) => onModeChosen(mode),
                ),
            ],
          ),
          Text(
            draft.mode.effectInWords,
            style: textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          Text('لمين؟', style: textTheme.titleSmall),
          if (canChooseAudience)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final audience in GroupAudience.values)
                  NotebookChoiceChip(
                    key: GroupRuleSettingsSheetKeys.audienceFor(audience),
                    label: audience.label,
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
          Text('يبدأ من', style: textTheme.titleSmall),
          RuleStartChips(
            today: draft.today,
            startsOn: draft.startsOn,
            earliest: draft.earliestStart,
            onChosen: onStartChosen,
          ),
          Text('لحد', style: textTheme.titleSmall),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              NotebookChoiceChip(
                key: GroupRuleSettingsSheetKeys.endOpen,
                label: 'مفتوح',
                isSelected: endsOn == null,
                onSelected: (_) => onEndChosen(null),
              ),
              NotebookChoiceChip(
                key: GroupRuleSettingsSheetKeys.endOnDay,
                label: endsOn?.dayInWordsFrom(draft.today) ?? 'تاريخ',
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
            style: SpiritualNotebookColors.of(context).doneButtonStyle,
            onPressed: () => context.popIfCurrent(null),
            child: const Text('تمام'),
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
