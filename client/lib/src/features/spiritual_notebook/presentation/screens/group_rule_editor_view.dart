import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// The editor's form: «النوع», «لمين؟», «يبدأ من», «لحد», the weekdays and
/// their items, «+ بند» and the save button.
class GroupRuleEditorView extends StatelessWidget {
  final GroupRuleEditorState state;
  final int selectedWeekday;
  final ValueChanged<int> onWeekdaySelected;

  /// Asks for a first day other than today or tomorrow.
  final VoidCallback onPickStart;

  /// Asks for a last day.
  final VoidCallback onPickEnd;
  final VoidCallback onAddItem;
  final VoidCallback onSave;

  const GroupRuleEditorView({
    required this.state,
    required this.selectedWeekday,
    required this.onWeekdaySelected,
    required this.onPickStart,
    required this.onPickEnd,
    required this.onAddItem,
    required this.onSave,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<GroupRuleEditorCubit>();
    final textTheme = TextTheme.of(context);
    final mutedColor = ColorScheme.of(context).onSurfaceVariant;
    final draft = state.draft;
    final today = draft.today;
    final tomorrow = today.plusDays(1);
    final startsOn = draft.startsOn;
    final startsOnOtherDay = startsOn != today && startsOn != tomorrow;
    // An edit starts no earlier than the rule does.
    final earliestStart = draft.earliestStart;
    final endsOn = draft.endsOn;
    final isSaving = state.isSaving;

    return SingleChildScrollView(
      padding: const EdgeInsetsDirectional.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text('النوع', style: textTheme.titleSmall),
          SegmentedButton<GroupRuleMode>(
            segments: [
              for (final mode in GroupRuleMode.values)
                ButtonSegment(
                  value: mode,
                  label: Text(
                    mode.choiceLabel,
                    key: GroupRuleEditorViewKeys.modeFor(mode),
                  ),
                ),
            ],
            selected: {draft.mode},
            onSelectionChanged: isSaving
                ? null
                : (modes) => cubit.chooseMode(modes.first),
          ),
          Text(
            draft.mode.effectInWords,
            style: textTheme.bodySmall?.copyWith(color: mutedColor),
          ),
          if (draft case NewGroupRuleDraft(canChooseAudience: true)) ...[
            Text('لمين؟', style: textTheme.titleSmall),
            Wrap(
              spacing: 8,
              children: [
                for (final audience in GroupAudience.values)
                  FilterChip(
                    key: GroupRuleEditorViewKeys.audienceFor(audience),
                    label: Text(audience.label),
                    selected: draft.audiences.contains(audience),
                    onSelected: isSaving
                        ? null
                        : (_) => cubit.toggleAudience(audience),
                  ),
              ],
            ),
          ],
          Text('يبدأ من', style: textTheme.titleSmall),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                key: GroupRuleEditorViewKeys.startToday,
                label: const Text('النهارده'),
                selected: startsOn == today,
                onSelected: isSaving || earliestStart != today
                    ? null
                    : (_) => cubit.chooseStart(today),
              ),
              ChoiceChip(
                key: GroupRuleEditorViewKeys.startTomorrow,
                label: const Text('بكرة'),
                selected: startsOn == tomorrow,
                onSelected: isSaving || earliestStart.daysSince(tomorrow) > 0
                    ? null
                    : (_) => cubit.chooseStart(tomorrow),
              ),
              ChoiceChip(
                key: GroupRuleEditorViewKeys.startOtherDay,
                label: Text(startsOnOtherDay ? startsOn.dayAndMonth : 'تاريخ'),
                selected: startsOnOtherDay,
                onSelected: isSaving ? null : (_) => onPickStart(),
              ),
            ],
          ),
          Text('لحد', style: textTheme.titleSmall),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                key: GroupRuleEditorViewKeys.endOpen,
                label: const Text('مفتوح'),
                selected: endsOn == null,
                onSelected: isSaving ? null : (_) => cubit.chooseEnd(null),
              ),
              ChoiceChip(
                key: GroupRuleEditorViewKeys.endOnDay,
                label: Text(endsOn?.dayAndMonth ?? 'تاريخ'),
                selected: endsOn != null,
                onSelected: isSaving ? null : (_) => onPickEnd(),
              ),
            ],
          ),
          Text('البنود', style: textTheme.titleSmall),
          RuleWeekdaysEditor(
            selectedWeekday: selectedWeekday,
            items: draft.items,
            dayItems: {
              for (final item in draft.weekdays[selectedWeekday].items)
                item.key: item,
            },
            isSaving: isSaving,
            emptyText: 'لسه مفيش بنود. دوس «+ بند» وضيف أول بند.',
            onWeekdaySelected: onWeekdaySelected,
            onItemEnabledChanged: (item, {required enabled}) =>
                cubit.setItemEnabled(selectedWeekday, item, enabled: enabled),
            onTargetChanged: (item, target) =>
                cubit.setTarget(selectedWeekday, item, target),
          ),
          OutlinedButton(
            key: GroupRuleEditorViewKeys.addItem,
            onPressed: isSaving ? null : onAddItem,
            child: const Text('+ بند'),
          ),
          FilledButton.icon(
            key: GroupRuleEditorViewKeys.save,
            onPressed: isSaving ? null : onSave,
            icon: const Icon(Symbols.save),
            label: Text(isSaving ? 'جاري الحفظ...' : 'حفظ القانون'),
          ),
        ],
      ),
    );
  }
}

abstract final class GroupRuleEditorViewKeys extends WidgetKeys {
  static const Key startToday = ValueKey(
    (GroupRuleEditorViewKeys, #startToday),
  );
  static const Key startTomorrow = ValueKey(
    (GroupRuleEditorViewKeys, #startTomorrow),
  );
  static const Key startOtherDay = ValueKey(
    (GroupRuleEditorViewKeys, #startOtherDay),
  );
  static const Key endOpen = ValueKey((GroupRuleEditorViewKeys, #endOpen));
  static const Key endOnDay = ValueKey((GroupRuleEditorViewKeys, #endOnDay));
  static const Key addItem = ValueKey((GroupRuleEditorViewKeys, #addItem));
  static const Key save = ValueKey((GroupRuleEditorViewKeys, #save));

  static Key modeFor(GroupRuleMode mode) =>
      ValueKey((GroupRuleEditorViewKeys, #modeFor, mode));
  static Key audienceFor(GroupAudience audience) =>
      ValueKey((GroupRuleEditorViewKeys, #audienceFor, audience));
}
