import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

class PersonSummary extends Equatable {
  final String personRef;
  final bool linked;
  final String? stage;
  final int? level;
  final int? part;
  final int? streak;
  final int? longestStreak;
  final TreeSnapshot? tree;
  final int? completeDaysLastWeek;
  final int? completeDaysLastMonth;
  final int? medals;
  final String? lastConfession;
  final String? lastCommunion;
  final bool needsEncouragement;
  final PersonContact? contact;

  @override
  List<Object?> get props => [
    personRef,
    linked,
    stage,
    level,
    part,
    streak,
    longestStreak,
    tree,
    completeDaysLastWeek,
    completeDaysLastMonth,
    medals,
    lastConfession,
    lastCommunion,
    needsEncouragement,
    contact,
  ];

  const PersonSummary({
    required this.personRef,
    required this.linked,
    required this.needsEncouragement,
    this.stage,
    this.level,
    this.part,
    this.streak,
    this.longestStreak,
    this.tree,
    this.completeDaysLastWeek,
    this.completeDaysLastMonth,
    this.medals,
    this.lastConfession,
    this.lastCommunion,
    this.contact,
  });

  factory PersonSummary.fromJson(Map<String, dynamic> json) {
    final rawTree = json['tree'];
    final rawContact = json['contact'];

    return PersonSummary(
      personRef: json['person_ref']?.toString() ?? '',
      linked: json['linked'] == true,
      stage: json['stage']?.toString(),
      level: (json['level'] as num?)?.toInt(),
      part: (json['part'] as num?)?.toInt(),
      streak: (json['streak'] as num?)?.toInt(),
      longestStreak: (json['longest_streak'] as num?)?.toInt(),
      tree: rawTree is Map<String, dynamic>
          ? TreeSnapshot.fromJson(rawTree)
          : null,
      completeDaysLastWeek: (json['complete_days_7d'] as num?)?.toInt(),
      completeDaysLastMonth: (json['complete_days_30d'] as num?)?.toInt(),
      medals: (json['medals'] as num?)?.toInt(),
      lastConfession: json['last_confession']?.toString(),
      lastCommunion: json['last_communion']?.toString(),
      needsEncouragement: json['needs_encouragement'] == true,
      contact: rawContact is Map<String, dynamic>
          ? PersonContact.fromJson(rawContact)
          : null,
    );
  }
}
