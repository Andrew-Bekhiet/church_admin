import 'package:equatable/equatable.dart';

class RuleItem extends Equatable {
  final String key;
  final String type;
  final int target;
  final bool core;

  /// Done or not done; any other type counts up to [target].
  bool get isCheck => type == 'check';

  @override
  List<Object?> get props => [key, type, target, core];

  const RuleItem({
    required this.key,
    required this.type,
    required this.target,
    required this.core,
  });

  factory RuleItem.fromJson(Map<String, dynamic> json) => RuleItem(
    key: json['key']?.toString() ?? '',
    type: json['type']?.toString() ?? 'check',
    target: (json['target'] as num?)?.toInt() ?? 1,
    core: json['core'] == true,
  );

  Map<String, dynamic> toWriteJson() => {
    'key': key,
    'target': target,
  };
}
