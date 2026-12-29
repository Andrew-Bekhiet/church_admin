import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/services/database_service.dart';
import 'package:church_admin/src/core/services/functions_service.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/data_entry/application/group_edit/group_form_controller.dart';
import 'package:church_admin/src/features/data_entry/application/object_edit/default_meeting_save_cubit.dart';
import 'package:church_admin/src/features/data_entry/domain/group_edit/group_edit_intent.dart';
import 'package:church_admin/src/features/data_entry/domain/models/group.dart';
import 'package:church_admin/src/features/data_entry/domain/models/service.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/default_meeting_fields.dart';
import 'package:church_admin/src/features/entity_kit/application/object_edit/functions_photo_uploader.dart';
import 'package:church_admin/src/features/entity_kit/domain/object_edit/object_edit_error.dart';
import 'package:church_admin/src/features/entity_kit/presentation/screens/edit_object/edit_object_scaffold.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_color_field.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_date_range_field.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_single_object_selection_field.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/object_selection_preview.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:material_ui/material_ui.dart';

class EditGroupScreen extends StatefulWidget {
  static const int _validityYearsAhead = 5;

  final GroupEditIntent intent;

  const EditGroupScreen({required this.intent, super.key});

  @override
  State<EditGroupScreen> createState() => _EditGroupScreenState();
}

class _EditGroupScreenState extends State<EditGroupScreen> {
  final User? _currentUser = AuthBloc.I.currentUserData;
  final DateTime _today = DateUtils.dateOnly(DateTime.now());
  late final GroupFormController _form = GroupFormController(
    intent: widget.intent,
    servicesDAO: DatabaseService.I.services,
    currentUserId: _currentUser?.uid,
  );
  late final DefaultMeetingSaveCubit<Group> _saveCubit =
      DefaultMeetingSaveCubit(
        form: _form,
        dao: DatabaseService.I.groups,
        photoUploader: FunctionsPhotoUploader(FunctionsService.I),
        analyticsService: AnalyticsService.I,
        meetingOwner: _form,
        meetingsDAO: DatabaseService.I.meetings,
      );

  @override
  Widget build(BuildContext context) {
    return EditObjectScaffold<Group>(
      form: _form,
      saveCubit: _saveCubit,
      canDelete: (_) => _currentUser?.canDeleteData() ?? false,
      detailsRouteOf: (group) => ViewGroupRoute(id: group.id, group: group),
      fields: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AdvancedSingleObjectSelectionField<Service, ObjectEditError>(
            key: EditGroupScreenKeys.serviceField,
            field: _form.service,
            label: 'الخدمة',
            translateError: ObjectEditError.messageOf,
            listController: _form.servicesMatching,
            errorMaxLines: 2,
            previewBuilder: ObjectSelectionPreview.new,
          ),
          AdvancedDateRangeField<ObjectEditError>(
            field: _form.validity,
            label: 'الصلاحية',
            translateError: ObjectEditError.messageOf,
            firstDate: _today,
            lastDate: DateTime(
              _today.year + EditGroupScreen._validityYearsAhead,
              _today.month,
              _today.day,
            ),
          ),
          if (_form.defaultMeeting case final defaultMeeting?)
            DefaultMeetingFields(form: defaultMeeting),
          AdvancedColorField<ObjectEditError>(
            field: _form.color,
            translateError: ObjectEditError.messageOf,
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    unawaited(_saveCubit.close());
    _form.dispose();
    super.dispose();
  }
}

abstract final class EditGroupScreenKeys extends WidgetKeys {
  static const Key serviceField = ValueKey((
    EditGroupScreenKeys,
    #serviceField,
  ));
}
