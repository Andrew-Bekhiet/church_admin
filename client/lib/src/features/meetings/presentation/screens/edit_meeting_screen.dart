import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class EditMeetingScreen extends StatefulWidget {
  final MeetingEditIntent intent;

  const EditMeetingScreen({required this.intent, super.key});

  @override
  State<EditMeetingScreen> createState() => _EditMeetingScreenState();
}

class _EditMeetingScreenState extends State<EditMeetingScreen> {
  late final MeetingFormController _form = MeetingFormController(
    intent: widget.intent,
    rights: MeetingEditRights.of(AuthBloc.I.currentUserData),
    studyYearsDAO: DatabaseService.I.metadata.studyYears,
  );
  late final MeetingSaveCubit _saveCubit = MeetingSaveCubit(
    form: _form,
    meetings: DatabaseService.I.meetings,
    analyticsService: AnalyticsService.I,
  );

  @override
  Widget build(BuildContext context) {
    return ObjectSaveProgressSnackBar(
      progress: _saveCubit,
      child: DiscardChangesGuard(
        form: _form,
        editedEntity: () => _form.initialMeeting,
        child: Scaffold(
          appBar: AppBar(
            title: Text(_form.isCreate ? 'اجتماع جديد' : 'تعديل الاجتماع'),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.only(
              left: 8,
              right: 8,
              bottom: EditObjectScaffold.floatingActionButtonClearance,
            ),
            child: EditMeetingFields(form: _form),
          ),
          floatingActionButton: ObjectSaveButton(
            progress: _saveCubit,
            onPressed: _save,
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    final outcome = await _saveCubit.submit();
    if (!mounted) return;

    switch (outcome) {
      case ObjectSaved(:final object):
        _leaveAfterSave(object);

      case ObjectSaveFailed(
        :final error,
        :final stackTrace,
        :final attemptedObject,
      ):
        await LoggingService.I.showErrorDialogAndReport(
          context,
          LogRecord(
            error: error,
            stackTrace: stackTrace,
            data: {
              'initialMeeting': _form.savedMeeting?.toJson(),
              'newMeeting': attemptedObject.toJson(),
            },
          ),
        );

      case InvalidObject():
        AnalyticsService.I.track(
          FirstInvalidFieldFocus(
            _form.initialMeeting,
            invalidFieldCount: _form.countInvalidFieldsAndFocusFirstIfAny(),
          ),
        );

      case ObjectSavedButPhotoFailed() ||
          ObjectMoveOutOfSightDeclined() ||
          ObjectSaveAlreadyInProgress() ||
          ObjectSaveAbandonedBecauseEditorClosed():
        return;
    }
  }

  void _leaveAfterSave(Meeting saved) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: SavedMessage('تم بنجاح')),
    );
    if (_form.isCreate) {
      unawaited(
        ViewMeetingRoute(id: saved.id, meeting: saved).pushReplacement(context),
      );

      return;
    }

    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    unawaited(_saveCubit.close());
    _form.dispose();
    super.dispose();
  }
}
