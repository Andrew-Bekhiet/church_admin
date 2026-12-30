import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/utils/change_report.dart';
import 'package:church_admin/src/core/utils/globals.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/meetings/application/meeting_actions_cubit.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_action.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_edit_rights.dart';
import 'package:church_admin/src/features/meetings/presentation/screens/view_meeting_details.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/archive_meeting_dialog.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class ViewMeetingView extends ConsumerWidget {
  static const Duration _timeToUndo = Duration(seconds: 10);

  final Meeting meeting;

  const ViewMeetingView({required this.meeting, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authBloc = ref.read(authBlocProvider);
    final mayEdit = MeetingEditRights.of(
      authBloc.currentUserData,
    ).mayEdit(meeting);
    final isActive = !meeting.isArchived;

    return BlocBuilder<MeetingActionsCubit, MeetingAction?>(
      builder: (context, runningAction) => ViewMeetingDetails(
        meeting: meeting,
        runningAction: runningAction,
        onSetDefault:
            isActive &&
                !meeting.isDefault &&
                _mayEditOwner(authBloc.currentUserData)
            ? () => unawaited(_setDefault(context))
            : null,
        onArchive: isActive && mayEdit
            ? () => unawaited(_archiveAfterConfirming(context, authBloc))
            : null,
        onRestore: meeting.isArchived && mayEdit
            ? () => unawaited(_restore(context))
            : null,
      ),
    );
  }

  bool _mayEditOwner(User? user) => switch ((user, meeting.owner)) {
    (final user?, final owner?) => user.canEditObject(owner),
    _ => false,
  };

  Future<void> _setDefault(BuildContext context) async {
    final texts = Translations.of(context).meetings.meetingActions;
    final actions = context.read<MeetingActionsCubit>();
    final previousDefaultId = meeting.defaultMeetingIdOfOwner;

    await _runThenOfferUndoOrExplainFailure(
      context,
      () => actions.trySetDefault(meeting),
      doneMessage: switch (meeting) {
        Meeting(group: _?) => texts.becameDefaultOfGroup(name: meeting.name),
        _ => texts.becameDefaultOfService(name: meeting.name),
      },
      undo: previousDefaultId == null
          ? null
          : () => actions.tryReturnDefaultTo(previousDefaultId, meeting),
    );
  }

  Future<void> _archiveAfterConfirming(
    BuildContext context,
    AuthBloc authBloc,
  ) async {
    final texts = Translations.of(context).meetings.meetingActions;
    final actions = context.read<MeetingActionsCubit>();
    final wasDefault = meeting.isDefault;
    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (_) => ArchiveMeetingDialog(meeting: meeting),
    );
    if (isConfirmed != true) {
      AnalyticsService.I.track(MeetingArchiveDecline(meeting));

      return;
    }
    if (!context.mounted) return;

    await _runThenOfferUndoOrExplainFailure(
      context,
      () => actions.tryArchive(meeting),
      doneMessage: texts.archived,
      undo: wasDefault && !_mayEditOwner(authBloc.currentUserData)
          ? null
          : () => actions.tryRestore(
              meeting,
              asDefault: wasDefault,
              isUndo: true,
            ),
    );
  }

  Future<void> _restore(BuildContext context) {
    final actions = context.read<MeetingActionsCubit>();

    return _runThenOfferUndoOrExplainFailure(
      context,
      () => actions.tryRestore(meeting),
      doneMessage: Translations.of(context).meetings.meetingActions.restored,
      undo: () => actions.tryArchive(meeting, isUndo: true),
    );
  }

  Future<void> _runThenOfferUndoOrExplainFailure(
    BuildContext context,
    Future<bool> Function() action, {
    required String doneMessage,
    required Future<bool> Function()? undo,
  }) async {
    final undoLabel = Translations.of(context).meetings.meetingActions.undo;
    try {
      final isDone = await action();
      if (!isDone) return;

      scaffoldMessenger
        ?..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            persist: false,
            duration: _timeToUndo,
            content: Text(doneMessage, key: ViewMeetingViewKeys.doneMessage),
            action: undo == null
                ? null
                : SnackBarAction(
                    key: ViewMeetingViewKeys.undoButton,
                    label: undoLabel,
                    onPressed: () => unawaited(_undoOrSayItFailed(undo)),
                  ),
          ),
        );
    } on Exception catch (error, stackTrace) {
      final record = _recordOf(error, stackTrace);
      if (!context.mounted) {
        unawaited(LoggingService.I.error(record));

        return;
      }

      await LoggingService.I.showErrorDialogAndReport(context, record);
    }
  }

  Future<void> _undoOrSayItFailed(Future<bool> Function() undo) async {
    bool isUndone = false;
    try {
      isUndone = await undo();
    } on Exception catch (error, stackTrace) {
      unawaited(LoggingService.I.error(_recordOf(error, stackTrace)));
    }
    if (isUndone) return;

    scaffoldMessenger
      ?..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            t.meetings.meetingActions.undoFailed,
            key: ViewMeetingViewKeys.undoFailedMessage,
          ),
        ),
      );
  }

  LogRecord _recordOf(Object error, StackTrace stackTrace) => LogRecord(
    error: error,
    stackTrace: stackTrace,
    data: meeting.identifyForReport(),
  );
}

abstract final class ViewMeetingViewKeys extends WidgetKeys {
  static const Key doneMessage = ValueKey((ViewMeetingViewKeys, #doneMessage));
  static const Key undoButton = ValueKey((ViewMeetingViewKeys, #undoButton));
  static const Key undoFailedMessage = ValueKey((
    ViewMeetingViewKeys,
    #undoFailedMessage,
  ));
}
