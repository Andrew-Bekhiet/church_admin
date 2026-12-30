import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/utils/change_report.dart';
import 'package:church_admin/src/features/entity_kit/domain/object_edit/object_save_outcome.dart';
import 'package:church_admin/src/features/entity_kit/presentation/screens/edit_object/discard_changes_guard.dart';
import 'package:church_admin/src/features/entity_kit/presentation/screens/edit_object/edit_object_scaffold.dart';
import 'package:church_admin/src/features/entity_kit/presentation/screens/edit_object/object_save_button.dart';
import 'package:church_admin/src/features/entity_kit/presentation/screens/edit_object/object_save_progress_snack_bar.dart';
import 'package:church_admin/src/features/entity_kit/presentation/utils/save_error_dialog.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/saved_message.dart';
import 'package:church_admin/src/features/entity_kit/utils/focus_first_invalid_field.dart';
import 'package:church_admin/src/features/meetings/application/meeting_edit/meeting_form_controller.dart';
import 'package:church_admin/src/features/meetings/application/meeting_edit/meeting_save_cubit.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_edit_intent.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_edit_rights.dart';
import 'package:church_admin/src/features/meetings/presentation/screens/edit_meeting_fields.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class EditMeetingScreen extends ConsumerStatefulWidget {
  final MeetingEditIntent intent;

  const EditMeetingScreen({required this.intent, super.key});

  @override
  ConsumerState<EditMeetingScreen> createState() => _EditMeetingScreenState();
}

class _EditMeetingScreenState extends ConsumerState<EditMeetingScreen> {
  late final MeetingFormController _form = MeetingFormController(
    intent: widget.intent,
    rights: MeetingEditRights.of(ref.read(authBlocProvider).currentUserData),
    studyYearsDAO: ref.read(databaseServiceProvider).metadata.studyYears,
  );
  late final MeetingSaveCubit _saveCubit = MeetingSaveCubit(
    form: _form,
    meetings: ref.read(databaseServiceProvider).meetings,
    analyticsService: AnalyticsService.I,
  );

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).meetings.editMeeting;

    return ObjectSaveProgressSnackBar(
      progress: _saveCubit,
      child: DiscardChangesGuard(
        form: _form,
        editedEntity: () => _form.initialMeeting,
        child: Scaffold(
          appBar: AppBar(
            title: Text(_form.isCreate ? texts.createTitle : texts.editTitle),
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
        await LoggingService.I.showSaveErrorDialogAndReport(
          context,
          LogRecord(
            error: error,
            stackTrace: stackTrace,
            data: attemptedObject.describeChangeForReport(
              from: _form.savedMeeting,
            ),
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
      SnackBar(
        content: SavedMessage(
          Translations.of(context).entityKit.editObject.saved,
        ),
      ),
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
