import 'package:church_admin/church_admin.dart';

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
