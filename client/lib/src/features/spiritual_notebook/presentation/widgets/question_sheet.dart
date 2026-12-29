import 'dart:async';

import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/current_route.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/question_form_controller.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/new_rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/question_error.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_entry.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_edit.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/theme/spiritual_notebook_colors.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/bring_into_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/leaving_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/old_answers_note.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/question_error_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/question_change_preview.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/question_choices.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/question_sheet_header.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/question_text_field.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/unsaved_changes_guard.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/weekday_chips.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_text.dart';
import 'package:material_ui/material_ui.dart';

/// Writes a question, or edits one of the rule. A tap outside does not close
/// it, and leaving it with something typed asks first.
class QuestionSheet extends StatefulWidget {
  /// Closes with a [SetRuleQuestion], a [RemoveRuleItem] or nothing.
  static Future<RuleItemEdit?> show(
    BuildContext context, {
    required RuleEntry entry,
    bool isOwn = false,
    Widget Function(ValueChanged<String> onChosen)? suggestions,
    OldAnswersNote? oldAnswers,
  }) => showModalBottomSheet<RuleItemEdit>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    isDismissible: false,
    enableDrag: false,
    builder: (_) => QuestionSheet(
      key: QuestionSheetKeys.self,
      entry: entry,
      oldAnswers: oldAnswers,
      suggestions: suggestions,
      isOwn: isOwn,
    ),
  );

  static Future<NewQuestionItem?> showNew(
    BuildContext context, {
    bool isOwn = false,
    Widget Function(ValueChanged<String> onChosen)? suggestions,
  }) => showModalBottomSheet<NewQuestionItem>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    isDismissible: false,
    enableDrag: false,
    builder: (_) => QuestionSheet(
      key: QuestionSheetKeys.self,
      suggestions: suggestions,
      isOwn: isOwn,
    ),
  );

  /// The question to edit; none for a new one.
  final RuleEntry? entry;

  final OldAnswersNote? oldAnswers;

  /// Draws what to suggest, offered while the field is empty.
  final Widget Function(ValueChanged<String> onChosen)? suggestions;

  /// A question of his own: always private and never counted, so neither is
  /// asked.
  final bool isOwn;

  const QuestionSheet({
    this.isOwn = false,
    this.suggestions,
    this.entry,
    this.oldAnswers,
    super.key,
  });

  @override
  State<QuestionSheet> createState() => _QuestionSheetState();
}

class _QuestionSheetState extends State<QuestionSheet> {
  late final _form = QuestionFormController(editing: widget.entry);
  final _textSection = GlobalKey();
  final _daysSection = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);

    return ValueListenableBuilder(
      valueListenable: _form,
      builder: (_, form, child) => UnsavedChangesGuard(
        hasUnsavedChanges: form.wasModified,
        isSaving: false,
        words: LeavingWords.ruleEditor(isSaving: false),
        child: child ?? const SizedBox.shrink(),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.only(
            start: 20,
            top: 12,
            end: 20,
            bottom: 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 14,
            children: [
              QuestionSheetHeader(isNew: widget.entry == null),
              if (_form.isStanding)
                Text(
                  _form.question.text,
                  style: TextTheme.of(context).titleMedium,
                )
              else ...[
                KeyedSubtree(
                  key: _textSection,
                  child: QuestionTextField(_form.text),
                ),
                // Only into an empty field: one would replace what he typed.
                if (widget.suggestions case final suggestions?)
                  AdvancedFieldBuilder<String, QuestionError>(
                    field: _form.text,
                    builder: (_, text, _) => text.value.coreLength == 0
                        ? suggestions(_form.text.setValue)
                        : const SizedBox.shrink(),
                  ),
                QuestionChoices(
                  title: texts.notebookAnswers.question.answer,
                  field: _form.kind,
                  choices: [
                    for (final kind in AnswerKind.values)
                      (
                        QuestionSheetKeys.kindFor(kind),
                        texts.notebookAnswers.kind(kind: kind),
                        kind,
                      ),
                  ],
                ),
              ],
              if (!widget.isOwn) ...[
                QuestionChoices(
                  title: texts.notebookAnswers.question.reachesServants,
                  field: _form.visibility,
                  choices: [
                    for (final visibility in AnswerVisibility.values)
                      (
                        QuestionSheetKeys.visibilityFor(visibility),
                        texts.notebookAnswers.visibilityChoice(
                          visibility: visibility,
                        ),
                        visibility,
                      ),
                  ],
                ),
                AdvancedFieldBuilder<bool, QuestionError>(
                  field: _form.countsInPoints,
                  builder: (_, counts, _) => SwitchListTile(
                    key: QuestionSheetKeys.countsInPoints,
                    contentPadding: EdgeInsets.zero,
                    title: Text(texts.notebookAnswers.question.countsInPoints),
                    value: counts.value,
                    onChanged: _form.countsInPoints.setValue,
                  ),
                ),
              ],
              AdvancedFieldBuilder<Set<CoreWeekday>, QuestionError>(
                key: _daysSection,
                field: _form.days,
                builder: (_, days, _) => WeekdayChips(
                  days: days.value,
                  error: days.error?.messageIn(texts),
                  onChanged: _form.days.setValue,
                ),
              ),
              ListenableBuilder(
                listenable: _form.onValuesChanged,
                builder: (_, _) => QuestionChangePreview(
                  question: _form.question,
                  oldAnswers: widget.oldAnswers,
                  isOwn: widget.isOwn,
                ),
              ),
              FilledButton(
                key: QuestionSheetKeys.submit,
                style: SpiritualNotebookColors.of(context).submitButtonStyle,
                onPressed: () => unawaited(_submit()),
                child: Text(
                  widget.entry == null
                      ? texts.notebookAnswers.question.add
                      : texts.notebook.actions.done,
                ),
              ),
              if (widget.entry case final HeldRuleEntry entry)
                TextButton(
                  key: QuestionSheetKeys.remove,
                  style: TextButton.styleFrom(
                    foregroundColor: ColorScheme.of(context).error,
                  ),
                  onPressed: () => context.popIfCurrent<RuleItemEdit?>(
                    RemoveRuleItem(entry.item),
                  ),
                  child: Text(texts.notebookAnswers.question.remove),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    final chosen = await _form.validatedQuestion();
    if (chosen != null) {
      if (mounted) {
        switch (widget.entry) {
          case final entry?:
            context.popIfCurrent<RuleItemEdit?>(
              SetRuleQuestion(entry.item, chosen.question, chosen.days),
            );

          case null:
            context.popIfCurrent<NewQuestionItem?>(chosen);
        }
      }

      return;
    }
    await (_form.text.error != null ? _textSection : _daysSection)
        .bringIntoView();
  }

  @override
  void dispose() {
    _form.dispose();

    super.dispose();
  }
}

abstract final class QuestionSheetKeys extends WidgetKeys {
  static const Key self = ValueKey((QuestionSheetKeys, #self));
  static const Key close = ValueKey((QuestionSheetKeys, #close));
  static const Key text = ValueKey((QuestionSheetKeys, #text));
  static const Key textError = ValueKey((QuestionSheetKeys, #textError));
  static const Key countsInPoints = ValueKey(
    (QuestionSheetKeys, #countsInPoints),
  );
  static const Key preview = ValueKey((QuestionSheetKeys, #preview));
  static const Key oldAnswers = ValueKey((QuestionSheetKeys, #oldAnswers));
  static const Key submit = ValueKey((QuestionSheetKeys, #submit));
  static const Key remove = ValueKey((QuestionSheetKeys, #remove));

  static Key kindFor(AnswerKind kind) =>
      ValueKey((QuestionSheetKeys, #kindFor, kind));
  static Key visibilityFor(AnswerVisibility visibility) =>
      ValueKey((QuestionSheetKeys, #visibilityFor, visibility));
  static Key suggestionFor(int index) =>
      ValueKey((QuestionSheetKeys, #suggestionFor, index));
}
