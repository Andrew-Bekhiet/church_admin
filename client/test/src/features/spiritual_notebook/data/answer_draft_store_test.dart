import 'dart:async';

import 'package:church_admin/church_admin.dart';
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
    drafts = AnswerDraftStore();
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
