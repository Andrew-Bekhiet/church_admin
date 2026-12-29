import 'package:church_admin/src/features/meetings/domain/models/punch_window.dart';
import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';

class PunchWindowDraft extends Equatable {
  final TimeOfDay? start;
  final TimeOfDay? end;

  PunchWindow? get completed => switch ((start, end)) {
    (final start?, final end?) => PunchWindow(start: start, end: end),
    _ => null,
  };

  @override
  List<Object?> get props => [start, end];

  const PunchWindowDraft({this.start, this.end});

  PunchWindowDraft.from(PunchWindow? window)
    : start = window?.start,
      end = window?.end;
}
