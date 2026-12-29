import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/services/database_service.dart';
import 'package:church_admin/src/core/services/functions_service.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/data_entry/application/object_edit/default_meeting_save_cubit.dart';
import 'package:church_admin/src/features/data_entry/application/person_edit/person_metadata_catalog.dart';
import 'package:church_admin/src/features/data_entry/application/service_edit/service_form_controller.dart';
import 'package:church_admin/src/features/data_entry/domain/models/service.dart';
import 'package:church_admin/src/features/data_entry/domain/service_edit/service_edit_intent.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/default_meeting_fields.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/form_fields/advanced_study_year_range_field.dart';
import 'package:church_admin/src/features/entity_kit/application/object_edit/functions_photo_uploader.dart';
import 'package:church_admin/src/features/entity_kit/domain/object_edit/object_edit_error.dart';
import 'package:church_admin/src/features/entity_kit/presentation/screens/edit_object/edit_object_scaffold.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_color_field.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_single_object_selection_field.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/object_selection_preview.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:material_ui/material_ui.dart';

class EditServiceScreen extends StatefulWidget {
  final ServiceEditIntent intent;

  const EditServiceScreen({required this.intent, super.key});

  @override
  State<EditServiceScreen> createState() => _EditServiceScreenState();
}

class _EditServiceScreenState extends State<EditServiceScreen> {
  final User? _currentUser = AuthBloc.I.currentUserData;
  final PersonMetadataCatalog _metadata = PersonMetadataCatalog(
    DatabaseService.I.metadata,
    AnalyticsService.I,
  );
  late final ServiceFormController _form = ServiceFormController(
    intent: widget.intent,
    servicesDAO: DatabaseService.I.services,
    currentUserId: _currentUser?.uid,
  );
  late final DefaultMeetingSaveCubit<Service> _saveCubit =
      DefaultMeetingSaveCubit(
        form: _form,
        dao: DatabaseService.I.services,
        photoUploader: FunctionsPhotoUploader(FunctionsService.I),
        analyticsService: AnalyticsService.I,
        meetingOwner: _form,
        meetingsDAO: DatabaseService.I.meetings,
      );

  @override
  Widget build(BuildContext context) {
    return EditObjectScaffold<Service>(
      form: _form,
      saveCubit: _saveCubit,
      canDelete: (_) => _currentUser?.canDeleteData() ?? false,
      detailsRouteOf: (service) =>
          ViewServiceRoute(id: service.id, service: service),
      nameHint: 'اسم الخدمة',
      fields: Column(
        spacing: 24,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AdvancedSingleObjectSelectionField<Service, ObjectEditError>(
            field: _form.nextService,
            label: 'الخدمة التالية',
            translateError: ObjectEditError.messageOf,
            listController: _form.servicesMatching,
            errorMaxLines: 2,
            previewBuilder: ObjectSelectionPreview.new,
          ),
          AdvancedStudyYearRangeField<ObjectEditError>(
            key: EditServiceScreenKeys.studyYears,
            field: _form.studyYears,
            label: 'السنوات الدراسية',
            translateError: ObjectEditError.messageOf,
            studyYears: _metadata.studyYears,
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

abstract final class EditServiceScreenKeys extends WidgetKeys {
  static const Key studyYears = ValueKey((EditServiceScreenKeys, #studyYears));
}
