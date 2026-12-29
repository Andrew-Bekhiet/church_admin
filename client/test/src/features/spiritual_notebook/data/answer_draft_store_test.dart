import 'dart:async';

import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/answer_draft_store.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_draft.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_draft_id.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_verse.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/seen_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/stored_answer_draft.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const day = '2026-12-10';
  const id = AnswerDraftId(
    profileId: 'profile-1',
    day: day,
    itemKey: 'q_0a1b2c3d',
  );

  late AnswerDraftStore drafts;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    drafts = AnswerDraftStore(loggingService: LoggingService.I);
  });

  group('AnswerDraftStore', () {
    const stored = StoredAnswerDraft(
      draft: AnswerDraft(
        text: 'في القداس',
        verse: AnswerVerse(
          book: 'JHN',
          bookName: 'يوحنا',
          chapter: 3,
          verse: 16,
        ),
      ),
      seen: SeenQuestion(
        text: 'موقف حسّيت فيه بربنا؟',
        visibility: AnswerVisibility.private,
      ),
      base: AnswerDraft(text: 'قديم'),
    );

    test('reads back what it kept, verse and all', () async {
      await drafts.write(id, stored);

      expect(await drafts.read(id), stored);
    });

    test(
      'a write still under way does not bring back what was removed',
      () async {
        final slow = Completer<void>();
        var opened = 0;
        final store = AnswerDraftStore(
          getPreferences: () async {
            if (opened++ == 0) await slow.future;

            return SharedPreferences.getInstance();
          },
          loggingService: LoggingService.I,
        );

        final write = store.write(id, stored);
        final remove = store.remove(id);
        slow.complete();
        await (write, remove).wait;

        expect(await store.read(id), isNull);
      },
    );

    test('forgets every draft at sign-out and nothing else', () async {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString('theme', 'dark');
      await drafts.write(id, stored);

      await drafts.clear();

      expect(preferences.getKeys(), {'theme'});
    });

    AnswerDraftId idOn(String on) =>
        AnswerDraftId(profileId: 'profile-1', day: on, itemKey: 'q_1');

    test('drops a draft of eight days before and keeps one of seven', () async {
      await drafts.write(idOn('2026-12-02'), stored);
      await drafts.write(idOn('2026-12-03'), stored);

      await drafts.removeOlderThan(
        const CairoDay(year: 2026, month: 12, day: 3),
      );

      expect(await drafts.read(idOn('2026-12-02')), isNull);
      expect(await drafts.read(idOn('2026-12-03')), stored);
    });

    test('reads a draft with a field of another type as none', () async {
      await drafts.write(id, stored);
      final preferences = await SharedPreferences.getInstance();
      final key = preferences.getKeys().single;
      await preferences.setString(
        key,
        preferences
            .getString(key)!
            .replaceFirst('"chapter":3', '"chapter":"3"'),
      );

      expect(await drafts.read(id), isNull);
    });
  });
}
