import 'package:church_admin/src/features/spiritual_notebook/data/core_group_rules_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_http_client.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/book_verse_counts.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_config.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/split_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/verse_split.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_core_server.dart';

void main() {
  const countsPath = '/v1/bible/verse-counts';
  const splitPath = '/v1/bible/split';
  late FakeCoreServer server;
  late CoreGroupRulesApi api;

  setUp(() {
    server = FakeCoreServer();
    api = CoreGroupRulesApi(
      http: CoreHttpClient(
        dio: Dio()..httpClientAdapter = server,
        config: CoreApiConfig(baseUri: FakeCoreServer.baseUri),
      ),
    );
  });

  Future<VerseSplit> readSplit() => api.getVerseSplit(
    book: 'MAT',
    chapter: 5,
    perDay: 4,
    startDate: '2026-12-27',
    weekdays: {CoreWeekday.wednesday, CoreWeekday.sunday},
  );

  const counts = FakeCoreReply(200, {
    'items': [
      {
        'code': 'MAT',
        'verse_counts': [25, 23],
      },
    ],
  });

  test('the last verse of each chapter is read by book', () async {
    server.reply(countsPath, [counts]);

    expect(await api.getVerseCounts(), const [
      BookVerseCounts(code: 'MAT', verseCounts: [25, 23]),
    ]);
  });

  test('the verse counts are asked of the Core once', () async {
    server.reply(countsPath, [counts]);

    await api.getVerseCounts();
    await api.getVerseCounts();

    expect(server.requestsTo(countsPath), hasLength(1));
  });

  test('verse counts that could not be read are asked again', () async {
    server.reply(countsPath, [const FakeCoreReply.offline(), counts]);

    await expectLater(
      api.getVerseCounts(),
      throwsA(isA<CoreNetworkException>()),
    );

    expect((await api.getVerseCounts()).single.code, 'MAT');
  });

  test(
    'a split is asked with its chapter, pace, first day and weekdays',
    () async {
      server.reply(splitPath, [
        const FakeCoreReply(200, {
          'verse_count': 8,
          'last_day': '2026-12-30',
          'days': [
            {'date': '2026-12-27', 'from_verse': 1, 'to_verse': 4},
            {'date': '2026-12-30', 'from_verse': 5, 'to_verse': 8},
          ],
        }),
      ]);

      final split = await readSplit();

      expect(server.requests.single.uri.queryParameters, {
        'book': 'MAT',
        'chapter': '5',
        'per_day': '4',
        'start_date': '2026-12-27',
        'weekdays': '0,3',
      });
      expect(
        split,
        const VerseSplit(
          verseCount: 8,
          lastDay: '2026-12-30',
          days: [
            SplitDay(date: '2026-12-27', fromVerse: 1, toVerse: 4),
            SplitDay(date: '2026-12-30', fromVerse: 5, toVerse: 8),
          ],
        ),
      );
    },
  );

  test('a split the Core turns down is a refusal', () async {
    server.reply(splitPath, [
      FakeCoreReply.error(422, 'validation_failed'),
    ]);

    await expectLater(readSplit(), throwsA(isA<CoreValidationException>()));
  });
}
