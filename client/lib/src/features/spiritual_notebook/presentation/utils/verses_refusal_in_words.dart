import 'package:church_admin/church_admin.dart';

extension VersesRefusalInWords on VersesRefusal {
  String inWords(RuleWeek week, {required String where}) {
    final name = week.itemWith(itemKey)?.whole.nameInRule ?? 'الآيات';
    final today = CairoDay.today();
    final lead = switch (date) {
      final date? => '$name، يوم ${date.dayNameAndMonthFrom(today)}',
      null => name,
    };
    final number = verse?.inArabicDigits ?? '';
    final instead = verseInstead?.inArabicDigits ?? '';
    final start = ruleStart?.dayInWordsFrom(today) ?? '';

    return switch (reason) {
      .missingVerse =>
        '$lead: مفيش آية $number في الإصحاح ده. افتح البند وعدّلها.',
      .joinedVerse =>
        '$lead: الآية $number مكتوبة في سطر واحد مع الآية $instead، '
            'اختار $instead.',
      .dateBeforeRule =>
        '$lead: اليوم ده قبل أول يوم في القانون ($start). '
            'غيّر تاريخه أو شيله.',
      .startsAfterRule =>
        '$lead: الآيات دي بتبدأ بعد أول يوم للتعديل ($start). '
            'غيّر أول يوم، أو شيل البند وضيفه من جديد.',
      .tooManyDates =>
        '$lead: أقصى حاجة ${DatedVersesWindow.maxDates.inArabicDigits} يوم. '
            'شيل من الأيام.',
      .notAllowed =>
        '$lead: ما اتحفظش. ممكن الآيات تكون مقفولة $where. '
            'شيل بند الآيات وتقدر تحفظ الباقي.',
      .other =>
        '$lead: الآيات دي ما اتقبلتش. افتح البند وراجعها، '
            'أو شيله واحفظ الباقي.',
    };
  }
}
