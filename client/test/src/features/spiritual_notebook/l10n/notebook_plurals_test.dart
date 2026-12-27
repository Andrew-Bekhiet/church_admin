import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final texts = AppLocale.arEg.buildSync();

  void expectForms(String Function(int count) textOf, Map<int, String> forms) {
    for (final MapEntry(key: count, value: form) in forms.entries) {
      expect(textOf(count), form, reason: 'count = $count');
    }
  }

  test('a streak', () {
    expectForms((days) => texts.notebook.streak(days: days), {
      0: '٠ أيام ورا بعض',
      1: 'أول يوم',
      2: 'يومين ورا بعض',
      3: '٣ أيام ورا بعض',
      10: '١٠ أيام ورا بعض',
      11: '١١ يوم ورا بعض',
      100: '١٠٠ يوم ورا بعض',
      103: '١٠٣ أيام ورا بعض',
    });
  });

  test('the streak a servant just reached', () {
    expectForms(
      (days) => texts.notebookDay.notice.streakMilestone(days: days),
      {
        1: 'مبروك! وصلت لسلسلة يوم واحد',
        2: 'مبروك! وصلت لسلسلة يومين متواصلين',
        7: 'مبروك! وصلت لسلسلة ٧ أيام متواصلة',
        30: 'مبروك! وصلت لسلسلة ٣٠ يوم متواصل',
        100: 'مبروك! وصلت لسلسلة ١٠٠ يوم متواصل',
      },
    );
  });

  test('the next streak to reach', () {
    expectForms(
      (days) => texts.notebookDay.progressSheet.nextMilestone(days: days),
      {
        1: 'الهدف الجاي: سلسلة يوم واحد',
        2: 'الهدف الجاي: سلسلة يومين',
        7: 'الهدف الجاي: سلسلة ٧ أيام',
        30: 'الهدف الجاي: سلسلة ٣٠ يوم',
      },
    );
  });

  test('the marks the notebook refused', () {
    expectForms(
      (count) => texts.notebookDay.notice.marksRefused(count: count),
      {
        1: 'علامة كانت محفوظة من غير نت متسجلتش: النوتة رفضتها.',
        2: 'علامتين كانوا محفوظين من غير نت متسجلوش: النوتة رفضتهم.',
        3: '٣ علامات كانت محفوظة من غير نت متسجلتش: النوتة رفضتها.',
        11: '١١ علامة كانت محفوظة من غير نت متسجلتش: النوتة رفضتها.',
      },
    );
  });

  test('the marks waiting for the network', () {
    expectForms(
      (count) => texts.notebookDay.offlineBanner.queuedMarks(count: count),
      {
        1: 'فيه علامة محفوظة وهتتبعت أول ما النت يرجع',
        2: 'فيه علامتين محفوظين وهيتبعتوا أول ما النت يرجع',
        3: 'فيه ٣ علامات محفوظة وهتتبعت أول ما النت يرجع',
        11: 'فيه ١١ علامة محفوظة وهتتبعت أول ما النت يرجع',
      },
    );
  });

  test('the points of a servant or a member', () {
    expectForms(
      (points) => texts.notebookClass.leaderboard.points(points: points),
      {
        0: '٠ نقطة',
        1: 'نقطة واحدة',
        2: 'نقطتين',
        5: '٥ نقط',
        10: '١٠ نقط',
        11: '١١ نقطة',
        250: '٢٥٠ نقطة',
      },
    );
  });

  test('the members of a class', () {
    expectForms((count) => texts.notebookClass.memberCount(count: count), {
      0: '٠ مخدوم',
      1: 'مخدوم واحد',
      2: 'مخدومين',
      5: '٥ مخدومين',
      28: '٢٨ مخدوم',
    });
  });

  test('the pages of a book', () {
    expectForms(
      (count) => texts.notebookLibrary.book.pages(count: count),
      {1: 'صفحة واحدة', 2: 'صفحتين', 8: '٨ صفحات', 120: '١٢٠ صفحة'},
    );
  });

  test('the requests a screen reader reads on the bell', () {
    expectForms(
      (count) => texts.notebookRequests.bell.newRequests(count: count),
      {
        1: 'الطلبات، طلب جديد',
        2: 'الطلبات، طلبين جداد',
        9: 'الطلبات، ٩ جديدة',
        12: 'الطلبات، ١٢ جديدة',
      },
    );
  });

  test('the join requests approved at once', () {
    expectForms(
      (count) => texts.notebookRequests.outcome.linksApproved(count: count),
      {
        0: 'مفيش طلبات اتأكدت',
        1: 'تم تأكيد طلب واحد',
        2: 'تم تأكيد طلبين',
        3: 'تم تأكيد ٣ طلبات',
        11: 'تم تأكيد ١١ طلب',
      },
    );
  });

  test('the people a group rule reaches', () {
    final reach = texts.notebookRules.reach;

    expectForms((count) => reach.members(count: count), {
      1: 'هيوصل لمخدوم واحد',
      2: 'هيوصل لمخدومين اتنين',
      3: 'هيوصل لـ ٣ مخدومين',
      28: 'هيوصل لـ ٢٨ مخدوم',
    });
    expectForms((count) => reach.servants(count: count), {
      1: 'هيوصل لخادم واحد',
      2: 'هيوصل لخادمين اتنين',
      3: 'هيوصل لـ ٣ خدام',
      28: 'هيوصل لـ ٢٨ خادم',
    });
    expectForms((count) => reach.everyone(count: count), {
      1: 'هيوصل لشخص واحد',
      2: 'هيوصل لشخصين اتنين',
      3: 'هيوصل لـ ٣ أشخاص',
      28: 'هيوصل لـ ٢٨ شخص',
    });
  });
}
