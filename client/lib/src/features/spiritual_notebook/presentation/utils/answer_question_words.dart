import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/answer_question_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_answer.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/core_api_exception_user_message.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/leaving_words.dart';

extension AnswerQuestionWords on AnswerQuestionState {
  /// What is asked before leaving words that are not saved.
  LeavingWords get leavingWords {
    final isSaving = this is AnswerQuestionSaving;

    return LeavingWords(
      title: isSaving ? 'الإجابة بتتحفظ' : 'تسيب الإجابة؟',
      explanation: switch (this) {
        AnswerQuestionSaving() => 'لو خرجت دلوقتي مش هتعرف اتحفظت ولا لأ.',

        _ when isLost =>
          'ما اتحفظتش، ولو خرجت مش هتلاقيها تاني. انسخ كلامك لو محتاجه.',

        _ =>
          'لسه ما اتحفظتش. اللي كتبته هيفضل على الموبايل، وتقدر تحفظه '
              'طول ما اليوم مفتوح.',
      },
      confirmLabel: 'اخرج',
      cancelLabel: isSaving ? 'استنى' : 'كمّل',
    );
  }

  /// Why the words are not saved; none while nothing refused them.
  String? get refusalInWords => switch (this) {
    AnswerQuestionSaveFailed(:final error) => switch (error) {
      CoreValidationException(:final message) => 'الإجابة ما اتحفظتش: $message',

      CoreConflictException() => 'الإجابة ما اتحفظتش، احفظ تاني',

      _ => 'الإجابة ما اتحفظتش. ${error.userMessage}',
    },

    AnswerQuestionNotHeld() => 'الإجابة ما اتحفظتش زي ما كتبتها، احفظ تاني',

    AnswerQuestionChanged() =>
      'السؤال أو اللي بيقرا إجابتك اتغيّر، بص عليه فوق واحفظ تاني',

    AnswerQuestionDayClosed() when page.hasUnsavedWords =>
      'اليوم ده اتقفل وكلامك ما اتحفظش. انسخه لو محتاجه',

    AnswerQuestionGone() when page.hasUnsavedWords =>
      'السؤال ده اتشال من يومك وكلامك ما اتحفظش. انسخه لو محتاجه',

    AnswerQuestionInvalid() =>
      'الإجابة ما اتحفظتش، اكتب إجابتك في حدود '
          '${DayAnswer.maxTextLength.inArabicDigits} حرف',

    AnswerQuestionRestoring() ||
    AnswerQuestionEditing() ||
    AnswerQuestionRestored() ||
    AnswerQuestionSaving() ||
    AnswerQuestionSaved() ||
    AnswerQuestionDayClosed() ||
    AnswerQuestionGone() => null,
  };

  /// What the save bar says when no refusal has to be told.
  String? get noteInWords => switch (this) {
    AnswerQuestionSaved() => 'إجابتك اتحفظت',
    AnswerQuestionDayClosed() when !page.hasUnsavedWords =>
      page.question.answer == null
          ? 'اليوم ده اتقفل'
          : 'اليوم ده اتقفل، وإجابتك محفوظة',
    AnswerQuestionGone() when !page.hasUnsavedWords =>
      'السؤال ده اتشال من يومك',
    _ when isOpen => 'تقدر تعدّلها طول ما اليوم مفتوح',
    _ => null,
  };
}
