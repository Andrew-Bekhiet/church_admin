import 'dart:async';

import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/church_admin.dart';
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
    builder: (context) => QuestionSheet(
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
    builder: (context) => QuestionSheet(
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
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: _form,
    builder: (context, form, child) => UnsavedChangesGuard(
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
                  builder: (context, text, _) => text.value.coreLength == 0
                      ? suggestions(_form.text.setValue)
                      : const SizedBox.shrink(),
                ),
              QuestionChoices(
                title: 'الإجابة',
                field: _form.kind,
                choices: [
                  for (final kind in AnswerKind.values)
                    (QuestionSheetKeys.kindFor(kind), kind.label, kind),
                ],
              ),
            ],
            if (!widget.isOwn) ...[
              QuestionChoices(
                title: 'الإجابة توصل للخدام؟',
                field: _form.visibility,
                choices: [
                  for (final visibility in AnswerVisibility.values)
                    (
                      QuestionSheetKeys.visibilityFor(visibility),
                      visibility.choiceLabel,
                      visibility,
                    ),
                ],
              ),
              AdvancedFieldBuilder<bool, QuestionError>(
                field: _form.countsInPoints,
                builder: (context, counts, _) => SwitchListTile(
                  key: QuestionSheetKeys.countsInPoints,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('يحسب في النقط'),
                  value: counts.value,
                  onChanged: _form.countsInPoints.setValue,
                ),
              ),
            ],
            AdvancedFieldBuilder<Set<CoreWeekday>, QuestionError>(
              key: _daysSection,
              field: _form.days,
              builder: (context, days, _) => WeekdayChips(
                days: days.value,
                error: days.error?.message,
                onChanged: _form.days.setValue,
              ),
            ),
            ListenableBuilder(
              listenable: _form.onValuesChanged,
              builder: (context, _) => QuestionChangePreview(
                question: _form.question,
                oldAnswers: widget.oldAnswers,
                isOwn: widget.isOwn,
              ),
            ),
            FilledButton(
              key: QuestionSheetKeys.submit,
              style: SpiritualNotebookColors.of(context).submitButtonStyle,
              onPressed: () => unawaited(_submit()),
              child: Text(widget.entry == null ? 'ضيف السؤال' : 'تمام'),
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
                child: const Text('شيل السؤال'),
              ),
          ],
        ),
      ),
    ),
  );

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
