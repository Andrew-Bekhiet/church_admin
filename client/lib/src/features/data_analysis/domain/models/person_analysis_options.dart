import 'package:church_admin/src/features/attendance/domain/models/meeting.dart';
import 'package:material_ui/material_ui.dart' show DateTimeRange;

class PersonAnalysisOptions {
  final DateTimeRange dateRange;

  final List<Meeting> meetings;

  final bool confessionAnalysis;
  final bool kodasAnalysis;

  final bool visitHistoryAnalysis;
  final bool callHistoryAnalysis;
  final bool editHistoryAnalysis;
  PersonAnalysisOptions({
    required this.dateRange,
    this.meetings = const [],
    this.confessionAnalysis = true,
    this.kodasAnalysis = true,
    this.visitHistoryAnalysis = true,
    this.callHistoryAnalysis = true,
    this.editHistoryAnalysis = false,
  });

  PersonAnalysisOptions copyWith({
    DateTimeRange? dateRange,
    List<Meeting>? meetings,
    bool? confessionAnalysis,
    bool? kodasAnalysis,
    bool? visitHistoryAnalysis,
    bool? callHistoryAnalysis,
    bool? editHistoryAnalysis,
  }) {
    return PersonAnalysisOptions(
      dateRange: dateRange ?? this.dateRange,
      meetings: meetings ?? this.meetings,
      confessionAnalysis: confessionAnalysis ?? this.confessionAnalysis,
      kodasAnalysis: kodasAnalysis ?? this.kodasAnalysis,
      visitHistoryAnalysis: visitHistoryAnalysis ?? this.visitHistoryAnalysis,
      callHistoryAnalysis: callHistoryAnalysis ?? this.callHistoryAnalysis,
      editHistoryAnalysis: editHistoryAnalysis ?? this.editHistoryAnalysis,
    );
  }
}
