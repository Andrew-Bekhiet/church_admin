import 'dart:async';

import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/utils/current_route.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/answer_followers_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/answer_followers_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/answer_form_controller.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/answer_question_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/answer_question_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_draft.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_text_error.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_verse.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/question_to_answer.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/verse_picker_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/answer_question_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/bring_into_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/item_source_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/answer_question_header.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/answer_text_field.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/answer_verse_chip.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_save_bar.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/unsaved_changes_guard.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class AnswerQuestionScreen extends ConsumerStatefulWidget {
  final String profileId;
  final QuestionToAnswer question;
  final ValueChanged<DayView> onSaved;

  const AnswerQuestionScreen({
    required this.profileId,
    required this.question,
    required this.onSaved,
    super.key,
  });

  @override
  ConsumerState<AnswerQuestionScreen> createState() =>
      _AnswerQuestionScreenState();
}

class _AnswerQuestionScreenState extends ConsumerState<AnswerQuestionScreen> {
  late final AnswerQuestionCubit _cubit = AnswerQuestionCubit(
    profileId: widget.profileId,
    question: widget.question,
    questionsApi: ref.read(coreQuestionsApiProvider),
    notebookApi: ref.read(coreNotebookApiProvider),
    drafts: ref.read(answerDraftStoreProvider),
  );
  late final AnswerFollowersCubit _followers = AnswerFollowersCubit(
    profileId: widget.profileId,
    notebookApi: ref.read(coreNotebookApiProvider),
  );
  late final AnswerFormController _form = AnswerFormController(
    _cubit.state.page.draft,
  );
  final _textError = GlobalKey();
  bool _isTakingDraft = false;

  // The day holding his answer, if the screen is still there once saved.
  DayView? _savedDay;

  @override
  void initState() {
    super.initState();
    _form.text.addListener(_keep);
    _form.verse.addListener(_keep);
    unawaited(_cubit.load());
    unawaited(_followers.load());
  }

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);
    final hasKeyboard = MediaQuery.viewInsetsOf(context).bottom > 0;

    return BlocConsumer<AnswerQuestionCubit, AnswerQuestionState>(
      bloc: _cubit,
      listenWhen: (previous, current) =>
          previous.runtimeType != current.runtimeType ||
          current is AnswerQuestionDayClosed &&
              previous.page.draft != current.page.draft,
      listener: (_, state) {
        switch (state) {
          case AnswerQuestionRestored() ||
                  AnswerQuestionChanged() ||
                  AnswerQuestionDayClosed()
              when state.page.draft != _form.draft:
            _take(state.page.draft);

          case AnswerQuestionSaved(:final day):
            setState(() => _savedDay = day);
            widget.onSaved(day);

          case _:
        }
      },
      builder: (_, state) {
        final page = state.page;
        final question = page.question;

        return UnsavedChangesGuard(
          hasUnsavedChanges: page.hasUnsavedWords,
          isSaving: state is AnswerQuestionSaving,
          words: state.leavingWords,
          onLeaving: state.isLost
              ? () => unawaited(_cubit.leaveDroppingDraft())
              : _cubit.leaveKeepingDraft,
          closeWith: switch (_savedDay) {
            final day? => () => widget.onSaved(day),
            null => null,
          },
          child: Scaffold(
            appBar: AppBar(title: Text(texts.notebookAnswers.answer.title)),
            body: Column(
              children: [
                Expanded(
                  child: ListView(
                    key: AnswerQuestionScreenKeys.list,
                    padding: const EdgeInsetsDirectional.all(16),
                    children: [
                      Padding(
                        padding: const EdgeInsetsDirectional.only(bottom: 16),
                        child:
                            BlocBuilder<
                              AnswerFollowersCubit,
                              AnswerFollowersState
                            >(
                              bloc: _followers,
                              builder: (_, followers) => AnswerQuestionHeader(
                                question: question.seen.text,
                                askedBy: question.source?.tagIn(
                                  texts,
                                  toItsWriter: true,
                                ),
                                visibility: question.seen.visibility,
                                followers: followers,
                                newerAnswer: page.newerAnswer,
                                onRetryFollowers: () =>
                                    unawaited(_followers.load()),
                              ),
                            ),
                      ),
                      AdvancedFieldBuilder<AnswerVerse?, AnswerTextError>(
                        field: _form.verse,
                        builder: (_, verse, _) =>
                            question.answerKind != AnswerKind.verseText &&
                                verse.value == null
                            ? const SizedBox.shrink()
                            : Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  bottom: 12,
                                ),
                                child: AnswerVerseChip(
                                  verse: verse.value,
                                  onPick: state.isOpen
                                      ? () => unawaited(_pickVerse())
                                      : null,
                                  onRemove: state.isOpen
                                      ? () => _form.verse.setValue(null)
                                      : null,
                                ),
                              ),
                      ),
                      AnswerTextField(
                        _form.text,
                        isOpen: state.isOpen,
                        errorAnchor: _textError,
                      ),
                    ],
                  ),
                ),
                RuleSaveBar(
                  label: texts.notebook.actions.saveNow,
                  isSaving: state is AnswerQuestionSaving,
                  // Room for the field while the keyboard is up.
                  note: hasKeyboard ? null : state.noteInWords,
                  error: state.refusalInWords,
                  onSave: state.isLost || state is AnswerQuestionRestoring
                      ? null
                      : () => unawaited(_save()),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _keep() {
    if (!_isTakingDraft) _cubit.edit(_form.draft);
  }

  // Fills both fields from [draft]; half of it is not an edit of his.
  void _take(AnswerDraft draft) {
    _isTakingDraft = true;
    _form.fillFrom(draft);
    _isTakingDraft = false;
  }

  Future<void> _save() async {
    final isValid = await _form.validate();
    if (!mounted) return;
    if (isValid) return _cubit.save();
    await _textError.bringIntoView();
  }

  Future<void> _pickVerse() async {
    if (!context.isCurrentRoute) return;
    final verse = await VersePickerSheet.show(context);
    if (mounted && verse != null) _form.verse.setValue(verse);
  }

  @override
  void dispose() {
    _form.dispose();
    unawaited(_cubit.close());
    unawaited(_followers.close());

    super.dispose();
  }
}

abstract final class AnswerQuestionScreenKeys extends WidgetKeys {
  static const Key list = ValueKey((AnswerQuestionScreenKeys, #list));
  static const Key verse = ValueKey((AnswerQuestionScreenKeys, #verse));
  static const Key text = ValueKey((AnswerQuestionScreenKeys, #text));
  static const Key textError = ValueKey((AnswerQuestionScreenKeys, #textError));
}
