import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/application/object_edit/functions_photo_uploader.dart';
import 'package:church_admin/src/features/entity_kit/domain/object_edit/object_edit_error.dart';
import 'package:church_admin/src/features/entity_kit/presentation/screens/edit_object/edit_object_scaffold.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_color_field.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_single_object_selection_field.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/object_selection_preview.dart';
import 'package:church_admin/src/features/meetings/application/object_edit/default_meeting_save_cubit.dart';
import 'package:church_admin/src/features/meetings/application/service_edit/service_form_controller.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/meetings/domain/service_edit/service_edit_intent.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/default_meeting_fields.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/form_fields/advanced_study_year_range_field.dart';
import 'package:church_admin/src/features/people/application/person_edit/person_metadata_catalog.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class EditServiceScreen extends ConsumerStatefulWidget {
  final ServiceEditIntent intent;

  const EditServiceScreen({required this.intent, super.key});

  @override
  ConsumerState<EditServiceScreen> createState() => _EditServiceScreenState();
}

class _EditServiceScreenState extends ConsumerState<EditServiceScreen> {
  late final User? _currentUser = ref.read(authBlocProvider).currentUserData;
  late final PersonMetadataCatalog _metadata = PersonMetadataCatalog(
    ref.read(databaseServiceProvider).metadata,
    AnalyticsService.I,
  );
  late final ServiceFormController _form = ServiceFormController(
    intent: widget.intent,
    servicesDAO: ref.read(databaseServiceProvider).services,
    currentUserId: _currentUser?.uid,
  );
  late final DefaultMeetingSaveCubit<Service> _saveCubit =
      DefaultMeetingSaveCubit(
        form: _form,
        dao: ref.read(databaseServiceProvider).services,
        photoUploader: FunctionsPhotoUploader(
          ref.read(functionsServiceProvider),
        ),
        analyticsService: AnalyticsService.I,
        meetingOwner: _form,
        meetingsDAO: ref.read(databaseServiceProvider).meetings,
      );

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).meetings;

    return EditObjectScaffold<Service>(
      form: _form,
      saveCubit: _saveCubit,
      canDelete: (_) => _currentUser?.canDeleteData() ?? false,
      detailsRouteOf: (service) =>
          ViewServiceRoute(id: service.id, service: service),
      nameHint: texts.editService.nameHint,
      fields: Column(
        spacing: 24,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AdvancedSingleObjectSelectionField<Service, ObjectEditError>(
            field: _form.nextService,
            label: texts.serviceFields.nextService,
            translateError: (error) =>
                Translations.of(context).entityKit.editError(error: error),
            listController: _form.servicesMatching,
            errorMaxLines: 2,
            previewBuilder: ObjectSelectionPreview.new,
          ),
          AdvancedStudyYearRangeField<ObjectEditError>(
            key: EditServiceScreenKeys.studyYears,
            field: _form.studyYears,
            label: texts.editService.studyYears,
            translateError: (error) =>
                Translations.of(context).entityKit.editError(error: error),
            studyYears: _metadata.studyYears,
          ),
          if (_form.defaultMeeting case final defaultMeeting?)
            DefaultMeetingFields(form: defaultMeeting),
          AdvancedColorField<ObjectEditError>(
            field: _form.color,
            translateError: (error) =>
                Translations.of(context).entityKit.editError(error: error),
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
