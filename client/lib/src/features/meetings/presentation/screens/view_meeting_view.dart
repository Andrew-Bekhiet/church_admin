import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class ViewMeetingView extends StatelessWidget {
  static const Duration _timeToUndo = Duration(seconds: 10);

  final Meeting meeting;

  bool get _mayEditOwner => switch ((
    AuthBloc.I.currentUserData,
    meeting.owner,
  )) {
    (final user?, final owner?) => user.canEditObject(owner),
    _ => false,
  };

  const ViewMeetingView({required this.meeting, super.key});

  @override
  Widget build(BuildContext context) {
    final mayEdit = MeetingEditRights.of(
      AuthBloc.I.currentUserData,
    ).mayEdit(meeting);
    final isActive = !meeting.isArchived;

    return BlocBuilder<MeetingActionsCubit, MeetingAction?>(
      builder: (context, runningAction) => ViewMeetingDetails(
        meeting: meeting,
        runningAction: runningAction,
        onSetDefault: isActive && !meeting.isDefault && _mayEditOwner
            ? () => unawaited(_setDefault(context))
            : null,
        onArchive: isActive && mayEdit
            ? () => unawaited(_archiveAfterConfirming(context))
            : null,
        onRestore: meeting.isArchived && mayEdit
            ? () => unawaited(_restore(context))
            : null,
      ),
    );
  }

  Future<void> _setDefault(BuildContext context) async {
    final actions = context.read<MeetingActionsCubit>();
    final previousDefaultId = meeting.defaultMeetingIdOfOwner;

    await _runThenOfferUndoOrExplainFailure(
      context,
      () => actions.trySetDefault(meeting),
      doneMessage: switch (meeting) {
        Meeting(group: _?) =>
          'أصبح ${meeting.name} الاجتماع الافتراضي للمجموعة',
        _ => 'أصبح ${meeting.name} الاجتماع الافتراضي للخدمة',
      },
      undo: previousDefaultId == null
          ? null
          : () => actions.tryReturnDefaultTo(previousDefaultId, meeting),
    );
  }

  Future<void> _archiveAfterConfirming(BuildContext context) async {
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
      doneMessage: 'تمت أرشفة الاجتماع',
      undo: wasDefault && !_mayEditOwner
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
      doneMessage: 'تم إلغاء أرشفة الاجتماع',
      undo: () => actions.tryArchive(meeting, isUndo: true),
    );
  }

  Future<void> _runThenOfferUndoOrExplainFailure(
    BuildContext context,
    Future<bool> Function() action, {
    required String doneMessage,
    required Future<bool> Function()? undo,
  }) async {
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
                    label: 'تراجع',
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
        const SnackBar(
          content: Text(
            'تعذر التراجع',
            key: ViewMeetingViewKeys.undoFailedMessage,
          ),
        ),
      );
  }

  LogRecord _recordOf(Object error, StackTrace stackTrace) => LogRecord(
    error: error,
    stackTrace: stackTrace,
    data: {'meeting': meeting.toJson()},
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
