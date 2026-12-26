import 'dart:async';

import 'package:advanced_forms/advanced_forms.dart';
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
      child: ValueListenableBuilder<AdvancedFormState>(
        valueListenable: _form,
        builder: (context, formState, scaffold) => PopScope(
          canPop: !formState.wasModified,
          onPopInvokedWithResult: _confirmExit,
          child: scaffold!,
        ),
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
            invalidFieldCount: _form.focusFirstInvalidField(),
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

  Future<void> _confirmExit(bool didPop, Object? result) async {
    if (didPop) return;

    await DiscardChangesDialog.popAfterConfirmingDiscard(
      context,
      wasModified: _form.wasModified,
      editedEntity: () => _form.initialMeeting,
      result: result,
    );
  }

  @override
  void dispose() {
    unawaited(_saveCubit.close());
    _form.dispose();
    super.dispose();
  }
}
