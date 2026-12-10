import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

class RuleItem extends Equatable {
  /// What a free item's key starts with; the rest is 8 lowercase hex.
  static const String customKeyPrefix = 'c_';

  /// What a reading's key starts with; the rest is 8 lowercase hex.
  static const String readingKeyPrefix = 'r_';

  final String key;
  final CoreItemType type;
  final int target;
  final bool core;

  /// A free item's title, which the program does not name.
  final String? title;
  final ReadingSpec? reading;

  /// Who put the item in the rule; none from a Core that does not say.
  final ItemSource? source;

  /// Done or not done; any other type counts up to [target].
  bool get isCheck => type == CoreItemType.check;

  @override
  List<Object?> get props => [key, type, target, core, title, reading, source];

  const RuleItem({
    required this.key,
    required this.type,
    required this.target,
    required this.core,
    this.title,
    this.reading,
    this.source,
  });

  factory RuleItem.fromJson(Map<String, dynamic> json) {
    final rawReading = json['reading'];
    final rawSource = json['source'];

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
    );
  }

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

  RuleItem copyWith({int? target, ReadingSpec? reading}) => RuleItem(
    key: key,
    type: type,
    target: target ?? this.target,
    core: core,
    title: title,
    reading: reading ?? this.reading,
    source: source,
  );
}
