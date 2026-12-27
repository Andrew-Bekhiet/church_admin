import 'package:church_admin/src/core/widgets/session_replay_unmask.dart';
import 'package:church_admin/src/features/attendance/domain/models/meeting.dart';
import 'package:church_admin/src/features/data_entry/domain/models/area.dart';
import 'package:church_admin/src/features/data_entry/domain/models/class.dart';
import 'package:church_admin/src/features/data_entry/domain/models/group.dart';
import 'package:church_admin/src/features/data_entry/domain/models/service.dart';
import 'package:church_admin/src/features/data_entry/domain/models/study_year.dart';
import 'package:church_admin/src/features/data_entry/domain/models/viewable.dart';
import 'package:flutter/widgets.dart';

class UnmaskUnlessParishData extends StatelessWidget {
  final Viewable object;
  final Widget child;

  const UnmaskUnlessParishData({
    required this.object,
    required this.child,
    super.key,
  });

  @override
  Widget build(BuildContext context) => switch (object) {
    Service() ||
    Class() ||
    Group() ||
    Area() ||
    StudyYear() ||
    Meeting() => SessionReplayUnmask(child: child),
    _ => child,
  };
}
