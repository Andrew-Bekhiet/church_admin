import 'dart:async';

import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/application/object_edit/functions_photo_uploader.dart';
import 'package:church_admin/src/features/entity_kit/application/object_edit/object_save_cubit.dart';
import 'package:church_admin/src/features/entity_kit/domain/object_edit/object_edit_error.dart';
import 'package:church_admin/src/features/entity_kit/presentation/screens/edit_object/edit_object_scaffold.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_color_field.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_gender_field.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_single_object_selection_field.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/object_selection_preview.dart';
import 'package:church_admin/src/features/meetings/application/class_edit/class_form_controller.dart';
import 'package:church_admin/src/features/meetings/domain/class_edit/class_edit_intent.dart';
import 'package:church_admin/src/features/meetings/domain/models/class.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/form_fields/advanced_study_year_range_field.dart';
import 'package:church_admin/src/features/people/application/person_edit/person_metadata_catalog.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class EditClassScreen extends ConsumerStatefulWidget {
  final ClassEditIntent intent;

  const EditClassScreen({required this.intent, super.key});

  @override
  ConsumerState<EditClassScreen> createState() => _EditClassScreenState();
}

class _EditClassScreenState extends ConsumerState<EditClassScreen> {
  late final User? _currentUser = ref.read(authBlocProvider).currentUserData;
  late final PersonMetadataCatalog _metadata = PersonMetadataCatalog(
    ref.read(databaseServiceProvider).metadata,
    AnalyticsService.I,
  );
  late final ClassFormController _form = ClassFormController(
    intent: widget.intent,
    servicesDAO: ref.read(databaseServiceProvider).services,
    currentUserId: _currentUser?.uid,
  );
  late final ObjectSaveCubit<Class> _saveCubit = ObjectSaveCubit(
    form: _form,
    dao: ref.read(databaseServiceProvider).classes,
    photoUploader: FunctionsPhotoUploader(ref.read(functionsServiceProvider)),
    analyticsService: AnalyticsService.I,
  );

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).meetings;

    return EditObjectScaffold<Class>(
      form: _form,
      saveCubit: _saveCubit,
      canDelete: (_) => _currentUser?.canDeleteData() ?? false,
      detailsRouteOf: (class$) => ViewClassRoute(id: class$.id, $class: class$),
      nameHint: texts.editClass.nameHint,
      fields: Column(
        spacing: 24,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AdvancedGenderField<ObjectEditError>(
            field: _form.gender,
            maleLabel: texts.editClass.male,
            femaleLabel: texts.editClass.female,
            anyLabel: texts.editClass.any,
          ),
          AdvancedSingleObjectSelectionField<Service, ObjectEditError>(
            key: EditClassScreenKeys.serviceField,
            field: _form.service,
            label: texts.editClass.currentService,
            translateError: (error) =>
                Translations.of(context).entityKit.editError(error: error),
            listController: _form.servicesMatching,
            errorMaxLines: 2,
            previewBuilder: ObjectSelectionPreview.new,
          ),
          AdvancedFieldBuilder<Service?, ObjectEditError>(
            field: _form.service,
            builder: (_, _, _) => AdvancedStudyYearRangeField<ObjectEditError>(
              key: EditClassScreenKeys.studyYears,
              field: _form.studyYears,
              label: texts.editClass.studyYears,
              translateError: _describe,
              studyYears: _metadata.studyYears,
              clearable: false,
            ),
          ),
          AdvancedColorField<ObjectEditError>(
            field: _form.color,
            translateError: (error) =>
                Translations.of(context).entityKit.editError(error: error),
          ),
        ],
      ),
    );
  }

  String _describe(ObjectEditError error) => switch ((
    error,
    _form.service.fieldValue,
  )) {
    (
      ObjectEditError.studyYearsOutsideService,
      Service(studyYearFrom: final from?, studyYearTo: final to?),
    ) =>
      Translations.of(context).meetings.editClass
          .studyYearsOutsideService(from: from.name, to: to.name),
    _ => Translations.of(context).entityKit.editError(error: error),
  };

  @override
  void dispose() {
    unawaited(_saveCubit.close());
    _form.dispose();
    super.dispose();
  }
}

abstract final class EditClassScreenKeys extends WidgetKeys {
  static const Key serviceField = ValueKey((
    EditClassScreenKeys,
    #serviceField,
  ));
  static const Key studyYears = ValueKey((EditClassScreenKeys, #studyYears));
}
