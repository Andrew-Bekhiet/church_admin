import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/meetings_dao.dart';
import 'package:church_admin/src/features/entity_kit/domain/object_edit/object_save_outcome.dart';
import 'package:church_admin/src/features/entity_kit/domain/object_edit/object_save_progress.dart';
import 'package:church_admin/src/features/entity_kit/domain/object_edit/object_update_not_saved_exception.dart';
import 'package:church_admin/src/features/meetings/application/meeting_edit/meeting_form_controller.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MeetingSaveCubit extends Cubit<ObjectSaveProgress> {
  final MeetingFormController _form;
  final MeetingsDAO _meetings;
  final AnalyticsService _analyticsService;
  final Stopwatch _sinceFormOpened = Stopwatch()..start();

  bool get _editorWasClosed => isClosed || _form.isDisposed;

  MeetingSaveCubit({
    required this._form,
    required this._analyticsService,
    required this._meetings,
  }) : super(const NotSavingObject());

  Future<ObjectSaveOutcome<Meeting>> submit() async {
    if (state is! NotSavingObject) return const ObjectSaveAlreadyInProgress();

    final chosenSchedule = _form.chosenSchedule;
    emit(const SavingObject());
    final ObjectSaveOutcome<Meeting> outcome;
    try {
      outcome = await _validateThenSave();
    } finally {
      if (!isClosed) emit(const NotSavingObject());
    }
    _analyticsService.track(
      MeetingSaveAttempt(
        savedSchedule: _form.savedMeeting?.autoAttendanceSchedule,
        chosenSchedule: chosenSchedule,
        entity: switch (outcome) {
          ObjectSaved(object: final saved) => saved,
          _ => _form.initialMeeting,
        },
        isCreate: _form.isCreate,
        formOpenDuration: _sinceFormOpened.elapsed,
        outcome: outcome,
      ),
    );

    return outcome;
  }

  Future<ObjectSaveOutcome<Meeting>> _validateThenSave() async {
    final isValid = await _form.validate();
    if (_editorWasClosed) return const ObjectSaveAbandonedBecauseEditorClosed();
    if (!isValid) return const InvalidObject();

    final edited = _form.toMeeting();
    _form.markReadOnly();
    try {
      final saved = switch (_form.savedMeeting) {
        null => await _meetings.createObject(newObject: edited),
        final savedMeeting => await _updateOrThrow(savedMeeting, edited),
      };

      return _editorWasClosed
          ? const ObjectSaveAbandonedBecauseEditorClosed()
          : ObjectSaved(object: saved, movedOutOfSight: false);
    } on Exception catch (error, stackTrace) {
      return _editorWasClosed
          ? const ObjectSaveAbandonedBecauseEditorClosed()
          : ObjectSaveFailed(
              error: error,
              stackTrace: stackTrace,
              attemptedObject: edited,
            );
    } finally {
      if (!_form.isDisposed) _form.unmarkReadOnly();
    }
  }

  Future<Meeting> _updateOrThrow(Meeting saved, Meeting edited) async =>
      await _meetings.updateObject(oldObject: saved, newObject: edited) ??
      (throw ObjectUpdateNotSavedException(saved.id));
}
