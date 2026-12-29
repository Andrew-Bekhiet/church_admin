import 'dart:convert';

import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_view.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pins that a rule read and written without a change gives the same body,
/// over the Core's examples of verses (219 and 221).
void main() {
  Json json(String text) => jsonDecode(text) as Json;

  List<Json> written(String weekdays) => [
    for (final day in RuleView.fromJson(
      json('{"weekdays": $weekdays}'),
    ).weekdays)
      day.toWriteJson(),
  ];

  test('a split goes back as it was written, without the book name and last '
      'day the Core adds', () {
    const read = '''
      [{"weekday": 0, "items": [{"key": "v_0123abcd", "type": "check",
        "target": 1, "core": false, "title": "إنجيل متى ٥، ٤ آيات في اليوم",
        "verses": {"mode": "split", "book": "MAT", "book_name": "إنجيل متى",
          "chapter": 5, "per_day": 4, "start_date": "2026-12-26",
          "message": "اقرا بهدوء", "remind_at": "07:00",
          "last_day": "2027-01-06"}}]}]
    ''';
    const sent = '''
      [{"weekday": 0, "items": [{"key": "v_0123abcd", "target": 1,
        "verses": {"mode": "split", "book": "MAT", "chapter": 5, "per_day": 4,
          "start_date": "2026-12-26", "message": "اقرا بهدوء",
          "remind_at": "07:00"}}]}]
    ''';

    expect(written(read), jsonDecode(sent));
  });

  test('a rule with a reading and a question beside the verses keeps all '
      'three', () {
    const read = '''
      [{"weekday": 1, "items": [
        {"key": "bible", "type": "count", "target": 3, "core": true,
         "source": {"kind": "personal"}},
        {"key": "r_0123abcd", "type": "count", "target": 1, "core": false,
         "source": {"kind": "cohort", "cohort_id": "cohort-1",
           "cohort_name": "فصل تالتة", "rule_id": "rule-1",
           "set_by_name": "أبونا تادرس"},
         "reading": {"book": "ACT", "book_name": "أعمال الرسل",
           "from_chapter": 1, "to_chapter": 28, "start_date": "2026-12-26"}},
        {"key": "q_00000001", "type": "check", "target": 1, "core": false,
         "title": "إيه أكتر آية أثّرت فيك النهارده؟",
         "question": {"text": "إيه أكتر آية أثّرت فيك النهارده؟",
           "answer_kind": "verse_text", "visibility": "shared",
           "counts_in_points": false}},
        {"key": "v_0123abcd", "type": "check", "target": 1, "core": false,
         "title": "إنجيل متى ٥، ٤ آيات في اليوم",
         "verses": {"mode": "split", "book": "MAT", "book_name": "إنجيل متى",
           "chapter": 5, "per_day": 4, "start_date": "2026-12-26",
           "remind_at": null, "last_day": "2027-01-06"}}]}]
    ''';
    const sent = '''
      [{"weekday": 1, "items": [
        {"key": "bible", "target": 3},
        {"key": "r_0123abcd", "target": 1,
         "reading": {"book": "ACT", "from_chapter": 1, "to_chapter": 28,
           "start_date": "2026-12-26"}},
        {"key": "q_00000001", "target": 1,
         "question": {"visibility": "shared", "counts_in_points": false}},
        {"key": "v_0123abcd", "target": 1,
         "verses": {"mode": "split", "book": "MAT", "chapter": 5, "per_day": 4,
           "start_date": "2026-12-26", "remind_at": null}}]}]
    ''';

    expect(written(read), jsonDecode(sent));
  });

  test("verses by day go back with each weekday's own dates, a message only "
      'where one was written', () {
    const read = '''
      [{"weekday": 0, "items": [{"key": "v_00ff00ff", "type": "check",
        "target": 1, "core": false, "title": "آيات",
        "verses": {"mode": "by_day", "remind_at": null,
          "last_day": "2027-01-03", "days": [
            {"date": "2026-12-27", "book": "PSA", "book_name": "مزمور",
             "chapter": 23, "from_verse": 1, "to_verse": 3,
             "message": "احفظهم"},
            {"date": "2027-01-03", "book": "PSA", "book_name": "مزمور",
             "chapter": 23, "from_verse": 4, "to_verse": 6}]}}]},
       {"weekday": 3, "items": [{"key": "v_00ff00ff", "type": "check",
        "target": 1, "core": false, "title": "آيات",
        "verses": {"mode": "by_day", "remind_at": null,
          "last_day": "2027-01-03", "days": [
            {"date": "2026-12-30", "book": "MAT", "book_name": "إنجيل متى",
             "chapter": 5, "from_verse": 3, "to_verse": 3}]}}]}]
    ''';
    const sent = '''
      [{"weekday": 0, "items": [{"key": "v_00ff00ff", "target": 1,
        "verses": {"mode": "by_day", "remind_at": null, "days": [
          {"date": "2026-12-27", "book": "PSA", "chapter": 23,
           "from_verse": 1, "to_verse": 3, "message": "احفظهم"},
          {"date": "2027-01-03", "book": "PSA", "chapter": 23,
           "from_verse": 4, "to_verse": 6}]}}]},
       {"weekday": 3, "items": [{"key": "v_00ff00ff", "target": 1,
        "verses": {"mode": "by_day", "remind_at": null, "days": [
          {"date": "2026-12-30", "book": "MAT", "chapter": 5,
           "from_verse": 3, "to_verse": 3}]}}]}]
    ''';

    expect(written(read), jsonDecode(sent));
  });

  test('a mode this version does not know goes back unchanged', () {
    const read = '''
      [{"weekday": 0, "items": [{"key": "v_0123abcd", "type": "check",
        "target": 1, "core": false, "title": "آيات",
        "verses": {"mode": "by_week", "book_name": "إنجيل متى",
          "weeks": [{"n": 1}], "last_day": null}}]}]
    ''';
    const sent = '''
      [{"weekday": 0, "items": [{"key": "v_0123abcd", "target": 1,
        "verses": {"mode": "by_week", "book_name": "إنجيل متى",
          "weeks": [{"n": 1}], "last_day": null}}]}]
    ''';

    expect(written(read), jsonDecode(sent));
  });

  test('a rule without verses is written as before, and verses are written '
      'only for their own keys', () {
    const read = '''
      [{"weekday": 0, "items": [
        {"key": "c_0123abcd", "type": "check", "target": 1, "core": false,
         "title": "زيارة", "verses": {"mode": "by_week"}}]}]
    ''';
    const sent = '''
      [{"weekday": 0, "items": [{"key": "c_0123abcd", "target": 1,
        "custom": {"title": "زيارة", "type": "check"}}]}]
    ''';

    expect(written(read), jsonDecode(sent));
  });
}
