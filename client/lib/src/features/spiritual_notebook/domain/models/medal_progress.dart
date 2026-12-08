import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

class MedalProgress extends Equatable {
  final int value;
  final int goal;

  double get ratio => goal > 0 ? (value / goal).clamp(0.0, 1.0) : 0.0;

  /// How much is left to the goal.
  int get remaining => goal > value ? goal - value : 0;

  /// «٩ من ٣٠».
  String get inWords => '${value.inArabicDigits} من ${goal.inArabicDigits}';

  @override
  List<Object?> get props => [value, goal];

  const MedalProgress({
    required this.value,
    required this.goal,
  });

  factory MedalProgress.fromJson(Map<String, dynamic> json) => MedalProgress(
    value: (json['value'] as num?)?.toInt() ?? 0,
    goal: (json['goal'] as num?)?.toInt() ?? 0,
  );
}
