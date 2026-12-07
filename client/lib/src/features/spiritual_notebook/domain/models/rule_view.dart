import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

class RuleView extends Equatable {
  final RuleSource source;
  final String setByKind;
  final String? setByName;
  final String? effectiveDate;
  final List<RuleWeekday> weekdays;
  final List<RuleItem> offeredItems;
  final RuleView? upcoming;

  @override
  List<Object?> get props => [
    source,
    setByKind,
    setByName,
    effectiveDate,
    weekdays,
    offeredItems,
    upcoming,
  ];

  const RuleView({
    required this.source,
    required this.setByKind,
    required this.weekdays,
    required this.offeredItems,
    this.setByName,
    this.effectiveDate,
    this.upcoming,
  });

  factory RuleView.fromJson(Map<String, dynamic> json) {
    final rawSetBy = json['set_by'];
    final rawWeekdays = json['weekdays'];
    final rawOffered = json['offered_items'];
    final rawUpcoming = json['upcoming'];

    return RuleView(
      source: RuleSource.fromWire(json['source']?.toString()),
      setByKind: rawSetBy is Map<String, dynamic>
          ? rawSetBy['kind']?.toString() ?? 'program'
          : 'program',
      setByName: rawSetBy is Map<String, dynamic>
          ? rawSetBy['name']?.toString()
          : null,
      effectiveDate: json['effective_date']?.toString(),
      weekdays: rawWeekdays is List
          ? rawWeekdays
                .whereType<Map<String, dynamic>>()
                .map(RuleWeekday.fromJson)
                .toList()
          : const [],
      offeredItems: rawOffered is List
          ? rawOffered
                .whereType<Map<String, dynamic>>()
                .map(RuleItem.fromJson)
                .toList()
          : const [],
      upcoming: rawUpcoming is Map<String, dynamic>
          ? RuleView.fromJson(rawUpcoming)
          : null,
    );
  }
}
