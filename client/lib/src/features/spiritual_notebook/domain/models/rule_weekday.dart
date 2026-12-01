import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

class RuleWeekday extends Equatable {
  final int weekday;
  final List<RuleItem> items;

  @override
  List<Object?> get props => [weekday, items];

  const RuleWeekday({
    required this.weekday,
    required this.items,
  });

  factory RuleWeekday.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];

    return RuleWeekday(
      weekday: (json['weekday'] as num?)?.toInt() ?? 0,
      items: rawItems is List
          ? rawItems
                .whereType<Map<String, dynamic>>()
                .map(RuleItem.fromJson)
                .toList()
          : const [],
    );
  }

  Map<String, dynamic> toWriteJson() => {
    'weekday': weekday,
    'items': [for (final item in items) item.toWriteJson()],
  };
}
