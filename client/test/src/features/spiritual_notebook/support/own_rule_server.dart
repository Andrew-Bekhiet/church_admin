import 'dart:async';
import 'dart:typed_data';

import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:dio/dio.dart';

import 'fake_core_server.dart';

/// His own items and his rule, as the Core sends them.
abstract final class OwnRuleReplies {
  static const String profileId = 'p1';
  static const String ownRulePath = '/v1/profiles/p1/own-rule';
  static const String rulePath = '/v1/profiles/p1/rule';
  static const String booksPath = '/v1/bible/books';

  static Json free(String key, String title, {String source = 'own'}) => {
    'key': key,
    'type': 'check',
    'target': 1,
    'core': false,
    'title': title,
    'source': {'kind': source},
  };

  static Json visit() => free('c_0a1b2c3d', 'زيارة مريض');

  static List<Json> week(List<Json> Function(int weekday) itemsOf) => [
    for (int day = 0; day < 7; day++) {'weekday': day, 'items': itemsOf(day)},
  ];

  /// What the Core answers once it has taken the save [body].
  static FakeCoreReply taking(Json body) => FakeCoreReply(200, {
    'available': true,
    'effective_date': body['effective_date'],
    'weekdays': [
      for (final day in body['weekdays'] as List<Object?>)
        {
          'weekday': (day! as Json)['weekday'],
          'items': [
            for (final item in (day as Json)['items'] as List<Object?>)
              {
                ...item! as Json,
                ...?(item as Json)['custom'] as Json?,
                'source': {'kind': 'own'},
              },
          ],
        },
    ],
    'offered_items': <Json>[],
  });

  static FakeCoreReply ownRule(
    List<Json> Function(int weekday) itemsOf, {
    bool available = true,
    List<Json> offered = const [],
    String effectiveDate = '2026-12-20',
  }) => FakeCoreReply(200, {
    'available': available,
    'effective_date': effectiveDate,
    'weekdays': week(itemsOf),
    'offered_items': offered,
  });

  static FakeCoreReply rule([
    List<Json> Function(int weekday)? itemsOf,
    Json? upcoming,
  ]) => FakeCoreReply(200, {
    'source': 'program',
    'set_by_kind': 'program',
    'effective_date': '2026-11-01',
    'weekdays': week(itemsOf ?? (_) => []),
    'offered_items': <Json>[],
    'upcoming': ?upcoming,
  });
}

/// His own items: a read takes the next queued [reply], a save the next of
/// [saves], and with none of those left the Core takes what was sent.
class OwnRuleServer extends FakeCoreServer {
  final List<FutureOr<FakeCoreReply>> saves = [];

  /// How many of the next saves the Core keeps though no answer arrives.
  int savesKeptUnanswered = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.method != 'PUT' ||
        options.uri.path != OwnRuleReplies.ownRulePath) {
      return super.fetch(options, requestStream, cancelFuture);
    }
    requests.add(options);
    final FakeCoreReply reply;
    if (savesKeptUnanswered > 0) {
      savesKeptUnanswered--;
      this.reply(OwnRuleReplies.ownRulePath, [
        OwnRuleReplies.taking(options.data as Json),
      ]);
      reply = const FakeCoreReply.offline();
    } else {
      reply = saves.isEmpty
          ? OwnRuleReplies.taking(options.data as Json)
          : await saves.removeAt(0);
    }
    if (reply.isOffline) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'Offline',
      );
    }

    return reply.toResponseBody();
  }
}
