import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

class DayItem extends Equatable {
  final String key;
  final CoreItemType type;
  final int target;
  final int value;
  final bool core;

  /// A free item's title, which the program does not name.
  final String? title;

  /// A reading's chapters for this day.
  final ReadingSpec? reading;

  /// Who put the item in the day's rule; none from a Core that does not say.
  final ItemSource? source;

  /// The target his own or the default rule gives it, when a class's or
  /// service's `add` rule raised it to [target]; none when not raised.
  final int? ownTarget;

  /// The class's or service's rule that raised [target]; none when not
  /// raised.
  final ItemSource? raisedBy;

  bool get isCheck => type == CoreItemType.check;

  bool get isCompleted => value >= target && target > 0;

  /// What it is called: a free item's title, a reading's book and the day's
  /// chapters («أعمال الرسل ٣»), else the program's name for it.
  String get name =>
      title ?? reading?.dayInWords ?? NotebookItemCatalog.labelFor(key);

  /// Who put it in the day when a class's or service's rule did («من
  /// أبونا»); none for an item of his own or the default rule.
  String? get cohortSourceBrief => switch (source) {
    final source? when source.kind == RuleSource.cohort => source.briefInWords,
    _ => null,
  };

  /// [name], with the program's short name where a button is narrow.
  String get shortName =>
      title ?? reading?.dayInWords ?? NotebookItemCatalog.shortLabelFor(key);

  @override
  List<Object?> get props => [
    key,
    type,
    target,
    value,
    core,
    title,
    reading,
    source,
    ownTarget,
    raisedBy,
  ];

  const DayItem({
    required this.key,
    required this.type,
    required this.target,
    required this.value,
    required this.core,
    this.title,
    this.reading,
    this.source,
    this.ownTarget,
    this.raisedBy,
  });

  factory DayItem.fromJson(Map<String, dynamic> json) {
    final rawReading = json['reading'];
    final rawSource = json['source'];
    final rawRaisedBy = json['raised_by'];

    return DayItem(
      key: json['key']?.toString() ?? '',
      type: CoreItemType.fromWire(json['type']?.toString()),
      target: (json['target'] as num?)?.toInt() ?? 1,
      value: (json['value'] as num?)?.toInt() ?? 0,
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

  /// What a class's or service's rule did to its target («زوّده قانون فصل
  /// رابعة لـ ٩»); none when no rule raised it. [known] are the cohorts the
  /// app holds.
  String? raisedInWords({Iterable<CoreCohort> known = const []}) =>
      raisedBy?.raisedToInWords(target, known: known);

  DayItem copyWith({int? value}) => DayItem(
    key: key,
    type: type,
    target: target,
    value: value ?? this.value,
    core: core,
    title: title,
    reading: reading,
    source: source,
    ownTarget: ownTarget,
    raisedBy: raisedBy,
  );
}
