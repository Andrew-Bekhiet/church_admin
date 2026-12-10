import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart';

class RuleItem extends Equatable {
  /// What a free item's key starts with; the rest is 8 lowercase hex.
  static const String customKeyPrefix = 'c_';

  /// What a reading's key starts with; the rest is 8 lowercase hex.
  static const String readingKeyPrefix = 'r_';

  static const String _locale = 'ar_EG';

  final String key;
  final CoreItemType type;
  final int target;
  final bool core;

  /// A free item's title, which the program does not name.
  final String? title;
  final ReadingSpec? reading;

  /// Who put the item in the rule; none from a Core that does not say.
  final ItemSource? source;

  /// The target his own or the default rule gives it, when a class's or
  /// service's `add` rule raised it to [target]; none when not raised.
  final int? ownTarget;

  /// The class's or service's rule that raised [target]; none when not
  /// raised.
  final ItemSource? raisedBy;

  /// Done or not done; any other type counts up to [target].
  bool get isCheck => type == CoreItemType.check;

  /// The highest daily target the Core takes: a reading's chapters per day;
  /// none for any other item.
  int? get maxTarget => switch (reading) {
    null => null,
    _ => ReadingSpec.maxChaptersPerDay,
  };

  /// What it is called: a free item's title, a reading's book, else the
  /// program's name for it.
  String get name =>
      title ??
      reading?.bookName ??
      reading?.book ??
      NotebookItemCatalog.labelFor(key);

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
  RuleItem get own => RuleItem(
    key: key,
    type: type,
    target: ownTarget ?? target,
    core: core,
    title: title,
    reading: reading,
    source: source,
  );

  @override
  List<Object?> get props => [
    key,
    type,
    target,
    core,
    title,
    reading,
    source,
    ownTarget,
    raisedBy,
  ];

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

  factory RuleItem.fromJson(Map<String, dynamic> json) {
    final rawReading = json['reading'];
    final rawSource = json['source'];
    final rawRaisedBy = json['raised_by'];

    return RuleItem(
      key: json['key']?.toString() ?? '',
      type: CoreItemType.fromWire(json['type']?.toString()),
      target: (json['target'] as num?)?.toInt() ?? 1,
      core: json['core'] == true,
      title: json['title']?.toString(),
      reading: rawReading is Map<String, dynamic>
          ? ReadingSpec.fromJson(rawReading)
          : null,
      source: rawSource is Map<String, dynamic>
          ? ItemSource.fromJson(rawSource)
          : null,
      ownTarget: (json['own_target'] as num?)?.toInt(),
      raisedBy: rawRaisedBy is Map<String, dynamic>
          ? ItemSource.fromJson(rawRaisedBy)
          : null,
    );
  }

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
  Map<String, dynamic> toWriteJson() => {
    'key': key,
    'target': target,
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

  RuleItem copyWith({int? target, ReadingSpec? reading}) => RuleItem(
    key: key,
    type: type,
    target: target ?? this.target,
    core: core,
    title: title,
    reading: reading ?? this.reading,
    source: source,
    ownTarget: ownTarget,
    raisedBy: raisedBy,
  );
}
