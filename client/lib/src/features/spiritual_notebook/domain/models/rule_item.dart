import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:intl/intl.dart';

part 'rule_item.freezed.dart';
part 'rule_item.g.dart';

@freezed
@coreFromAndToJson
class RuleItem with _$RuleItem {
  /// What a free item's key starts with; the rest is 8 lowercase hex.
  static const String customKeyPrefix = 'c_';

  /// What a reading's key starts with; the rest is 8 lowercase hex.
  static const String readingKeyPrefix = 'r_';

  /// What a question's key starts with; the rest is 8 lowercase hex.
  static const String questionKeyPrefix = 'q_';

  static const String _locale = 'ar_EG';

  static const int _maxDailyTarget = 1000;

  @JsonKey(defaultValue: '')
  final String key;

  /// An absent type is a check; a type this version does not know counts,
  /// as the Core may add types. A written rule leaves it to the program.
  @JsonKey(
    defaultValue: CoreItemType.check,
    unknownEnumValue: CoreItemType.count,
    includeToJson: false,
  )
  final CoreItemType type;

  @JsonKey(defaultValue: 1)
  final int target;

  /// A written rule leaves it to the program.
  @JsonKey(defaultValue: false, includeToJson: false)
  final bool core;

  /// A free item's title, which the program does not name.
  @JsonKey(includeToJson: false)
  final String? title;

  @JsonKey(readValue: CoreJson.objectOrNull, includeToJson: false)
  final ReadingSpec? reading;

  /// Who put the item in the rule; none from a Core that does not say.
  @JsonKey(readValue: CoreJson.objectOrNull, includeToJson: false)
  final ItemSource? source;

  /// The target his own or the default rule gives it, when a class's or
  /// service's `add` rule raised it to [target]; none when not raised.
  @JsonKey(includeToJson: false)
  final int? ownTarget;

  /// The class's or service's rule that raised [target]; none when not
  /// raised.
  @JsonKey(readValue: CoreJson.objectOrNull, includeToJson: false)
  final ItemSource? raisedBy;

  /// Done or not done; any other type counts up to [target].
  bool get isCheck => type == CoreItemType.check;

  RuleItemSection get section => RuleItemSection.of(key, isCheck: isCheck);

  /// The highest daily target the Core takes: a reading's chapters per day;
  /// none for any other item.
  int? get maxTarget => switch (reading) {
    null => null,
    _ => ReadingSpec.maxChaptersPerDay,
  };

  int get highestTarget => maxTarget ?? _maxDailyTarget;

  /// What it is called: a free item's title, a reading's book, else the
  /// program's name for it.
  String get name => _nameOfItsOwn ?? NotebookItemCatalog.labelFor(key);

  /// [name] as short as a tile takes it.
  String get tileName => _nameOfItsOwn ?? NotebookItemCatalog.tileLabelFor(key);

  String? get _nameOfItsOwn => [
    title,
    reading?.bookName,
    reading?.book,
  ].nonNulls.firstWhereOrNull((name) => name.isNotEmpty);

  /// Its name, and a reading's chapters per day in brackets («أعمال الرسل
  /// (إصحاح في اليوم)»), so a list of items parted by commas reads it as one
  /// item. No «·»: next to «٣ إصحاحات» it reads as «٠».
  String get summary => switch (reading) {
    null => name,
    _ => '$name ($_chaptersPerDay)',
  };

  /// What its name leaves out: a reading's chapters and how many a day
  /// («من إصحاح ١ لحد ٢٨، إصحاح في اليوم»), or «بند حر» for a free item.
  String? get detailInWords => switch ((reading, title)) {
    (final reading?, _) => '${reading.chaptersInWords}، $_chaptersPerDay',
    (null, final String _) => 'بند حر',
    _ => null,
  };

  String get _chaptersPerDay => Intl.plural(
    target,
    one: 'إصحاح في اليوم',
    two: 'إصحاحين في اليوم',
    few: '${target.inArabicDigits} إصحاحات في اليوم',
    other: '${target.inArabicDigits} إصحاح في اليوم',
    locale: _locale,
  );

  /// The item as his own or the default rule holds it: at its own target,
  /// so a change to his rule never writes a class's raise into it.
  RuleItem get own => copyWith(
    target: ownTarget ?? target,
    ownTarget: null,
    raisedBy: null,
  );

  const RuleItem({
    required this.key,
    required this.type,
    required this.target,
    required this.core,
    this.title,
    this.reading,
    this.source,
    this.ownTarget,
    this.raisedBy,
  });

  factory RuleItem.fromJson(Json json) => _$RuleItemFromJson(json);

  /// Where it comes from when a class's or service's rule put it there
  /// («من قانون فصل رابعة، حطّه بيشوي»); none for an item of his own or the
  /// default rule, which the rule's header names. [known] are the cohorts
  /// the app holds.
  String? cohortSourceInWords({Iterable<CoreCohort> known = const []}) =>
      switch (source) {
        final source? when source.kind == RuleSource.cohort => source.inWords(
          known: known,
        ),
        _ => null,
      };

  /// What a class's or service's rule did to its target («زوّده قانون فصل
  /// رابعة لـ ٩»); none when no rule raised it. [known] are the cohorts the
  /// app holds.
  String? raisedInWords({Iterable<CoreCohort> known = const []}) =>
      raisedBy?.raisedToInWords(target, known: known);

  /// The entry of a weekday the Core takes: a free item carries its title
  /// and type, a reading its range, as the Core keeps them only in the rule.
  Json toWriteJson() => {
    ..._$RuleItemToJson(this),
    if (title case final title? when key.startsWith(customKeyPrefix))
      'custom': {'title': title, 'type': type.wireName},
    if (reading case final reading? when key.startsWith(readingKeyPrefix))
      'reading': reading.toWriteJson(),
  };

  /// The item with a reading that starts on [day] (`YYYY-MM-DD`) unless it
  /// already has a first day, so a new reading counts its chapters from the
  /// day the rule or its new version starts.
  RuleItem withReadingStart(String day) => switch (reading) {
    final reading? when reading.startDate == null => copyWith(
      reading: reading.copyWith(startDate: day),
    ),
    _ => this,
  };

  RuleItem withTargetWithinLimits(int target) =>
      copyWith(target: target.clamp(1, highestTarget));
}
