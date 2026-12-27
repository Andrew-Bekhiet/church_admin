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
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_date_range_field.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_single_object_selection_field.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/object_selection_preview.dart';
import 'package:church_admin/src/features/meetings/application/group_edit/group_form_controller.dart';
import 'package:church_admin/src/features/meetings/application/object_edit/default_meeting_save_cubit.dart';
import 'package:church_admin/src/features/meetings/domain/group_edit/group_edit_intent.dart';
import 'package:church_admin/src/features/meetings/domain/models/group.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/default_meeting_fields.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class EditGroupScreen extends ConsumerStatefulWidget {
  static const int _validityYearsAhead = 5;

  final GroupEditIntent intent;

  const EditGroupScreen({required this.intent, super.key});

  @override
  ConsumerState<EditGroupScreen> createState() => _EditGroupScreenState();
}

class _EditGroupScreenState extends ConsumerState<EditGroupScreen> {
  late final User? _currentUser = ref.read(authBlocProvider).currentUserData;
  final DateTime _today = DateUtils.dateOnly(DateTime.now());
  late final GroupFormController _form = GroupFormController(
    intent: widget.intent,
    servicesDAO: ref.read(databaseServiceProvider).services,
    currentUserId: _currentUser?.uid,
  );
  late final DefaultMeetingSaveCubit<Group> _saveCubit =
      DefaultMeetingSaveCubit(
        form: _form,
        dao: ref.read(databaseServiceProvider).groups,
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
            label: texts.groupFields.service,
            translateError: (error) =>
                Translations.of(context).entityKit.editError(error: error),
            listController: _form.servicesMatching,
            errorMaxLines: 2,
            previewBuilder: ObjectSelectionPreview.new,
          ),
          AdvancedDateRangeField<ObjectEditError>(
            field: _form.validity,
            label: texts.editGroup.validity,
            translateError: (error) =>
                Translations.of(context).entityKit.editError(error: error),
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

abstract final class EditGroupScreenKeys extends WidgetKeys {
  static const Key serviceField = ValueKey((
    EditGroupScreenKeys,
    #serviceField,
  ));
}
