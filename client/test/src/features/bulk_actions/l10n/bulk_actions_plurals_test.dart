import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final texts = AppLocale.arEg.buildSync().bulkActions;

  test('a selection count takes the Arabic plural form its number needs', () {
    final expected = {
      0: '${0.inArabicDigits} محدد',
      1: 'محدد واحد',
      2: 'محددان',
      3: '${3.inArabicDigits} محددين',
      10: '${10.inArabicDigits} محددين',
      11: '${11.inArabicDigits} محددًا',
      99: '${99.inArabicDigits} محددًا',
      100: '${100.inArabicDigits} محدد',
      101: '${101.inArabicDigits} محدد',
      102: '${102.inArabicDigits} محدد',
      103: '${103.inArabicDigits} محددين',
      111: '${111.inArabicDigits} محددًا',
    };

    for (final MapEntry(key: n, value: words) in expected.entries) {
      expect(
        texts.selectedCount(count: n),
        words,
        reason: 'n = $n',
      );
    }
  });

  test('a delay in seconds takes the Arabic plural form its number needs', () {
    final expected = {
      0: '${0.inArabicDigits} ثانية',
      1: 'ثانية واحدة',
      2: 'ثانيتين',
      3: '${3.inArabicDigits} ثوانٍ',
      10: '${10.inArabicDigits} ثوانٍ',
      11: '${11.inArabicDigits} ثانية',
      99: '${99.inArabicDigits} ثانية',
      100: '${100.inArabicDigits} ثانية',
      101: '${101.inArabicDigits} ثانية',
      102: '${102.inArabicDigits} ثانية',
      103: '${103.inArabicDigits} ثوانٍ',
      111: '${111.inArabicDigits} ثانية',
    };

    for (final MapEntry(key: n, value: words) in expected.entries) {
      expect(
        texts.delay(seconds: n),
        words,
        reason: 'n = $n',
      );
    }
  });

  test('"has a phone" agrees with one, two or more people', () {
    final expected = {
      0: 'لديهم رقم',
      1: 'لديه رقم',
      2: 'لديهما رقم',
      3: 'لديهم رقم',
      11: 'لديهم رقم',
      102: 'لديهم رقم',
    };

    for (final MapEntry(key: n, value: words) in expected.entries) {
      expect(texts.haveAPhone(count: n), words, reason: 'n = $n');
    }
  });

  test('the start button counts people in the Arabic plural form', () {
    final expected = {
      0: 'ابدأ مع ${0.inArabicDigits} مخدومين',
      1: 'ابدأ مع مخدوم واحد',
      2: 'ابدأ مع مخدومَين',
      3: 'ابدأ مع ${3.inArabicDigits} مخدومين',
      11: 'ابدأ مع ${11.inArabicDigits} مخدومًا',
      100: 'ابدأ مع ${100.inArabicDigits} مخدوم',
    };

    for (final MapEntry(key: n, value: words) in expected.entries) {
      expect(
        texts.compose.start(count: n),
        words,
        reason: 'n = $n',
      );
    }
  });

  test('the note on people without a phone agrees with their count', () {
    const inSummaryTail = 'بدون رقم هاتف — ستجدهم في الملخص لتضيف أرقامهم';
    const addFirstForEveryone =
        'لا يوجد رقم هاتف لأيٍّ منهم — أضف أرقامهم من صفحاتهم أولًا';
    final inSummary = {
      1: 'مخدوم واحد بدون رقم هاتف — ستجده في الملخص لتضيف رقمه',
      2: 'مخدومان بدون رقم هاتف — ستجدهما في الملخص لتضيف رقميهما',
      3: '${3.inArabicDigits} مخدومين $inSummaryTail',
      11: '${11.inArabicDigits} مخدومًا $inSummaryTail',
      100: '${100.inArabicDigits} مخدوم $inSummaryTail',
    };
    final addFirst = {
      1: 'هذا المخدوم بدون رقم هاتف — أضف رقمه من صفحته أولًا',
      2: 'المخدومان بدون رقم هاتف — أضف رقميهما من صفحتيهما أولًا',
      3: addFirstForEveryone,
      11: addFirstForEveryone,
    };

    for (final MapEntry(key: n, value: words) in inSummary.entries) {
      expect(
        texts.compose.withoutPhoneInSummary(count: n),
        words,
        reason: 'n = $n',
      );
    }
    for (final MapEntry(key: n, value: words) in addFirst.entries) {
      expect(texts.compose.withoutPhoneAddFirst(count: n), words);
    }
  });

  test('up-next names count the others in the Arabic plural form', () {
    final expected = {
      1: 'أ، ب وآخر',
      2: 'أ، ب وآخران',
      3: 'أ، ب و${3.inArabicDigits} آخرين',
      11: 'أ، ب و${11.inArabicDigits} آخر',
    };

    for (final MapEntry(key: n, value: words) in expected.entries) {
      expect(
        texts.queue.namesAndOthers(
          names: 'أ، ب',
          count: n,
        ),
        words,
        reason: 'n = $n',
      );
    }
  });

  test('the summary tails agree with one, two or more unreached people', () {
    expect(
      texts.summaryHeader.notSentYetTail(count: 1),
      ' لم تُرسل له بعد — راجعه بالأسفل.',
    );
    expect(
      texts.summaryHeader.notSentYetTail(count: 2),
      ' لم تُرسل لهما بعد — راجعهما بالأسفل.',
    );
    expect(
      texts.summaryHeader.notSentYetTail(count: 3),
      ' لم تُرسل لهم بعد — راجعهم بالأسفل.',
    );
    expect(
      texts.summaryHeader.notSentTail(count: 1),
      ' لم تُرسل له — تابعه بالأسفل.',
    );
    expect(
      texts.summaryHeader.notSentTail(count: 2),
      ' لم تُرسل لهما — تابعهما بالأسفل.',
    );
    expect(
      texts.summaryHeader.notSentTail(count: 11),
      ' لم تُرسل لهم — تابعهم بالأسفل.',
    );
  });
}
