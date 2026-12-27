import 'dart:math';

import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/repos/sync_kv_store.dart';
import 'package:church_admin/src/core/utils/to_coptic_date.dart';
import 'package:church_admin/src/features/advanced_search/application/advanced_queries_metadata.dart';
import 'package:church_admin/src/features/advanced_search/application/advanced_query_parser.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/advanced_query.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/filter.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/birthday_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/order_by.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/home/domain/models/home_daily_data_type.dart';
import 'package:clock/clock.dart';
import 'package:collection/collection.dart';
import 'package:intl/intl.dart';

const kCopticMonthsNames = [
  'توت',
  'بابه',
  'هاتور',
  'كيهك',
  'طوبه',
  'أمشير',
  'برمهات',
  'بشنس',
  'بؤونه',
  'أبيب',
  'مسرى',
  'باؤونه',
  'نسيئ',
];

class HomeDailyDataRepository {
  static HomeDailyDataRepository get I =>
      globalProviderContainer.read(homeDailyDataRepositoryProvider);

  final Clock _clock;
  final SyncKVStore<Map<dynamic, dynamic>> _currentIndexes;

  final List<List<String>> _sneksarData;
  final List<String> _versesData;
  final List<String> _sayingData;

  final AdvancedQueryParser _advancedQueryParser;

  const HomeDailyDataRepository({
    required this._sneksarData,
    required this._sayingData,
    required this._currentIndexes,
    required this._versesData,
    required this._advancedQueryParser,
    Clock? clock,
  }) : _clock = clock ?? const Clock();

  Future<List<String>> getTodaysBirthdaysData() async {
    final birthdaysQuery = getTodaysBirthdaysQuery();

    if (birthdaysQuery == null) {
      return [];
    }

    final personsStream = _advancedQueryParser.createPaginatableStream(
      birthdaysQuery,
    );
    final persons = await personsStream.first;
    await personsStream.dispose();

    return persons.map((p) => p.name).toList();
  }

  AdvancedQuery? getTodaysBirthdaysQuery() {
    final now = DateTime.now();

    return AdvancedQuery(
      name: 'أعياد الميلاد',
      queryableType: AdvancedQueriesMetadata().person,
      filters: [
        Filter(
          PersonFields().birthday,
          BirthdayOperator.equals,
          BirthdayOperator.valueFormat.format(now),
        ),
      ],
      orderBy: [
        OrderBy(field: PersonFields().birthdate),
        OrderBy(field: PersonFields().name),
      ],
    );
  }

  String getVerse({bool forceRefresh = false}) {
    return _versesData[_getOrGenerateRandomFor(
          HomeDailyDataType.verse,
          forceRefresh,
        )]
        .trim();
  }

  String getSaying({bool forceRefresh = false}) {
    return _sayingData[_getOrGenerateRandomFor(
          HomeDailyDataType.saying,
          forceRefresh,
        )]
        .trim();
  }

  String getTodaysSneksar() {
    final (:day, :month, year: _) = _clock.now().toCopticDate();

    final sneksarText = _sneksarData[month - 1][day - 1].trim();

    final headerText = _getSneksarHeader();

    return '$headerText\n\n$sneksarText';
  }

  String _getSneksarHeader() {
    final now = _clock.now();
    final (:day, :month, :year) = now.toCopticDate();

    final numberFormat = NumberFormat('#', 'ar_EG');

    return '${numberFormat.format(day)}'
        ' '
        '${kCopticMonthsNames[month - 1]}'
        ' '
        '${numberFormat.format(year)}'
        ' - '
        '${DateFormat('d MMMM yyyy', 'ar-EG').format(now)}';
  }

  int _getOrGenerateRandomFor(HomeDailyDataType type, bool forceRefresh) {
    return _maybeGenerateIndexes(forceRefresh ? type : null)[type.name] as int;
  }

  Map<dynamic, dynamic> _maybeGenerateIndexes([
    HomeDailyDataType? forceRefreshType,
  ]) {
    final now = _clock.now();
    final isoDate = now.toIso8601String().split('T').first;

    Map<dynamic, dynamic>? data = _currentIndexes.get(isoDate);

    if (data != null && forceRefreshType == null) {
      return data;
    }

    final random = Random();

    _versesData.max;
    final verseIndex = random.nextInt(_versesData.length);
    final sayingIndex = random.nextInt(_sayingData.length);

    data = {
      ...?data,
      if (forceRefreshType == null ||
          forceRefreshType == HomeDailyDataType.verse)
        HomeDailyDataType.verse.name: verseIndex,
      if (forceRefreshType == null ||
          forceRefreshType == HomeDailyDataType.saying)
        HomeDailyDataType.saying.name: sayingIndex,
    };

    _currentIndexes.put(isoDate, data);

    return data;
  }
}
