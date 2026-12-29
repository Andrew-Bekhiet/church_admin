import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/dated_passage.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/cairo_day_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:intl/intl.dart';

part 'rule_verses.freezed.dart';
part 'rule_verses.g.dart';

sealed class RuleVerses {
  /// The book and chapter it starts in; none for a mode this version does not
  /// know.
  String? get name;

  const RuleVerses();

  /// A shape this version cannot read is kept as it was sent.
  factory RuleVerses.fromJson(Json json) {
    if (SplitVerses.reads(json)) return SplitVerses.fromJson(json);
    if (DatedVerses.reads(json)) return DatedVerses.fromJson(json);

    return UnknownVerses(json);
  }

  /// The weekdays it is put on when [chosen] are asked for and [held] have it.
  Set<CoreWeekday> weekdaysAmong(
    Set<CoreWeekday> chosen, {
    required Set<CoreWeekday> held,
  }) => chosen;

  /// What the entry of [weekday] holds of it.
  RuleVerses onWeekday(CoreWeekday weekday) => switch (this) {
    final DatedVerses dated => dated.copyWith(
      days: dated.days.where((passage) => passage.weekday == weekday).toList(),
    ),
    final other => other,
  };

  RuleVerses startingOn(String day) => switch (this) {
    final SplitVerses split when split.startDate == null => split.copyWith(
      startDate: day,
    ),
    final other => other,
  };

  RuleVerses keepingStartOf(RuleVerses? held) => switch (this) {
    final SplitVerses split => split.keepingStartOf(held),
    final other => other,
  };

  /// The Core's last day holds for the weekdays it was counted on.
  RuleVerses withoutLastDay() => switch (this) {
    final SplitVerses split => split.copyWith(lastDay: null),
    final other => other,
  };

  RuleVerses withoutLastDayUpTo(CairoDay? end) => switch (this) {
    SplitVerses(:final lastDay)
        when end != null &&
            (CairoDay.tryParseWire(lastDay)?.daysSince(end) ?? 0) > 0 =>
      this,
    _ => withoutLastDay(),
  };

  RuleVerses withoutMessage() => switch (this) {
    final SplitVerses split => split.copyWith(message: null),
    final DatedVerses dated => dated.copyWith(
      days: [
        for (final passage in dated.days) passage.copyWith(message: null),
      ],
    ),
    final UnknownVerses unknown => unknown,
  };

  bool writesSameAs(RuleVerses other) => const DeepCollectionEquality().equals(
    toWriteJson(),
    other.toWriteJson(),
  );

  String? detailFrom(CairoDay today, {CairoDay? endsOn});

  Json toWriteJson();
}

/// A chapter cut into [perDay] verses for each day the item is in the rule.
@freezed
@coreFromAndToJson
class SplitVerses extends RuleVerses with _$SplitVerses {
  static const String wireMode = 'split';

  static const String _locale = 'ar_EG';

  static bool reads(Json json) =>
      json['mode'] == wireMode &&
      json['book'] is String &&
      json['chapter'] is int &&
      json['per_day'] is int &&
      json['book_name'] is String? &&
      json['start_date'] is String? &&
      json['message'] is String? &&
      json['remind_at'] is String? &&
      json['last_day'] is String?;

  @JsonKey(defaultValue: '')
  final String book;

  @JsonKey(includeToJson: false)
  final String? bookName;

  @JsonKey(defaultValue: 1)
  final int chapter;

  @JsonKey(defaultValue: 1)
  final int perDay;

  @JsonKey(includeIfNull: false)
  final String? startDate;

  @JsonKey(includeIfNull: false)
  final String? message;

  /// The hour of the push, as `HH:00`; none for no push.
  final String? remindAt;

  @JsonKey(includeToJson: false)
  final String? lastDay;

  @override
  String get name => '${bookName ?? book} ${chapter.inArabicDigits}';

  const SplitVerses({
    required this.book,
    required this.chapter,
    required this.perDay,
    this.bookName,
    this.startDate,
    this.message,
    this.remindAt,
    this.lastDay,
  });

  factory SplitVerses.fromJson(Json json) => _$SplitVersesFromJson(json);

  @override
  String detailFrom(CairoDay today, {CairoDay? endsOn}) {
    final pace = Intl.plural(
      perDay,
      one: 'آية في اليوم',
      two: 'آيتين في اليوم',
      few: '${perDay.inArabicDigits} آيات في اليوم',
      other: '${perDay.inArabicDigits} آية في اليوم',
      locale: _locale,
    );

    return switch (CairoDay.tryParseWire(lastDay)) {
      final last? when endsOn != null && last.daysSince(endsOn) > 0 =>
        '$pace، ${endsOn.ruleEndBeforeChapterFrom(today)}',
      final last? => '$pace، لحد ${last.dayInWordsFrom(today)}',
      null => pace,
    };
  }

  /// A split of the same chapter without a first day takes that of [held], or
  /// the Core starts it again.
  @override
  RuleVerses keepingStartOf(RuleVerses? held) => switch (held) {
    SplitVerses(:final startDate?)
        when this.startDate == null &&
            held.book == book &&
            held.chapter == chapter =>
      copyWith(startDate: startDate),
    _ => this,
  };

  @override
  Json toWriteJson() => {'mode': wireMode, ..._$SplitVersesToJson(this)};
}

/// A passage chosen for each date. A weekday's entry holds only the dates
/// that fall on it.
@freezed
@coreFromAndToJson
class DatedVerses extends RuleVerses with _$DatedVerses {
  static const String wireMode = 'by_day';

  static const String _locale = 'ar_EG';

  static bool reads(Json json) =>
      json['mode'] == wireMode &&
      json['remind_at'] is String? &&
      json['last_day'] is String? &&
      switch (json['days']) {
        final List<dynamic> days => days.every(DatedPassage.reads),
        _ => false,
      };

  @JsonKey(defaultValue: <DatedPassage>[], includeToJson: false)
  final List<DatedPassage> days;

  final String? remindAt;

  @JsonKey(includeToJson: false)
  final String? lastDay;

  @override
  String? get name =>
      days.sortedBy((passage) => passage.date).firstOrNull?.name;

  const DatedVerses({required this.days, this.remindAt, this.lastDay});

  factory DatedVerses.fromJson(Json json) => _$DatedVersesFromJson(json);

  @override
  String? detailFrom(CairoDay today, {CairoDay? endsOn}) {
    if (days.isEmpty) return null;
    final count = Intl.plural(
      days.length,
      one: 'يوم واحد',
      two: 'يومين',
      few: '${days.length.inArabicDigits} أيام',
      other: '${days.length.inArabicDigits} يوم',
      locale: _locale,
    );
    final next = days
        .map((passage) => CairoDay.tryParseWire(passage.date))
        .nonNulls
        .where((day) => day.daysSince(today) >= 0)
        .sortedBy<num>((day) => day.daysSince(today))
        .firstOrNull;

    return next == null
        ? '$count، مفيش أيام جاية'
        : '$count، الجاي ${next.dayInWordsFrom(today)}';
  }

  @override
  Set<CoreWeekday> weekdaysAmong(
    Set<CoreWeekday> chosen, {
    required Set<CoreWeekday> held,
  }) => {
    for (final passage in days) ?passage.weekday,
  };

  /// The order of the dates says nothing.
  @override
  bool writesSameAs(RuleVerses other) =>
      other is DatedVerses &&
      other.remindAt == remindAt &&
      const UnorderedIterableEquality<Object?>(DeepCollectionEquality()).equals(
        days.map((passage) => passage.toWriteJson()),
        other.days.map((passage) => passage.toWriteJson()),
      );

  @override
  Json toWriteJson() => {
    'mode': wireMode,
    ..._$DatedVersesToJson(this),
    'days': [for (final passage in days) passage.toWriteJson()],
  };
}

/// Verses in a mode or shape this version does not know: shown by the item's
/// title, never edited, and written back unchanged.
final class UnknownVerses extends RuleVerses with Equatable {
  final Json json;

  @override
  String? get name => null;

  @override
  List<Object?> get props => [json];

  const UnknownVerses(this.json);

  @override
  String? detailFrom(CairoDay today, {CairoDay? endsOn}) => null;

  @override
  Set<CoreWeekday> weekdaysAmong(
    Set<CoreWeekday> chosen, {
    required Set<CoreWeekday> held,
  }) => held.isEmpty ? chosen : held;

  @override
  Json toWriteJson() => json;
}
