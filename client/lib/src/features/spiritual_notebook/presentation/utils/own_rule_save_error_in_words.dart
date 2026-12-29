import 'package:church_admin/src/features/spiritual_notebook/application/own_rule_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/verses_refusal.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/core_api_exception_user_message.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/verses_refusal_in_words.dart';

/// Why the servant's own items were not saved.
extension OwnRuleSaveErrorInWords on OwnRuleNotSaved {
  String get inWords => switch (this) {
    OwnRuleSaveUnconfirmed() =>
      'ما اتأكدناش إن بنودك اتحفظت. راجع تاريخ الموبايل ووقته وجرّب تاني.',
    OwnRuleSaveWithdrawn() => 'بنودك مش متاحة دلوقتي، فما حفظناش حاجة.',
    OwnRuleNotChecked(:final error) =>
      'ما قدرناش نراجع قانونك، فما حفظناش حاجة. ${error.userMessage}',
    OwnRuleChangedElsewhere() =>
      'بنودك اتغيّرت من مكان تاني. حطينا تعديلاتك على الموجود دلوقتي، '
          'راجعها واحفظ تاني.',
    OwnRuleSaveFailed(
      error: final CoreValidationException error,
    ) =>
      VersesRefusal.firstIn(error.fields)?.inWords(draft, where: 'عندك') ??
          '${error.userMessage}\n${error.message}',
    OwnRuleSaveFailed(:final error) => error.userMessage,
  };
}
