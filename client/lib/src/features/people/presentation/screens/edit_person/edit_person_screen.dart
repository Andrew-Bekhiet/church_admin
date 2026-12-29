import 'dart:async';

import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/contacts/application/family_roles_cubit.dart';
import 'package:church_admin/src/features/entity_kit/application/object_edit/functions_photo_uploader.dart';
import 'package:church_admin/src/features/entity_kit/presentation/utils/save_error_dialog.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/delete_confirmation_dialog.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/discard_changes_dialog.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/move_out_of_sight_confirmation_dialog.dart';
import 'package:church_admin/src/features/maps/data/models/spatial.dart';
import 'package:church_admin/src/features/maps/presentation/widgets/edit_person_location_map.dart';
import 'package:church_admin/src/features/people/application/person_edit/person_form_controller.dart';
import 'package:church_admin/src/features/people/application/person_edit/person_metadata_catalog.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/people/domain/person_edit/person_edit_intent.dart';
import 'package:church_admin/src/features/people/domain/person_edit/person_save_outcome.dart';
import 'package:church_admin/src/features/people/domain/person_edit/person_save_progress.dart';
import 'package:church_admin/src/features/people/presentation/screens/edit_person/edit_person_contacts_import.dart';
import 'package:church_admin/src/features/people/presentation/screens/edit_person/edit_person_save_button.dart';
import 'package:church_admin/src/features/people/presentation/screens/edit_person/edit_person_save_progress_message.dart';
import 'package:church_admin/src/features/people/presentation/screens/edit_person/edit_person_scroll_view.dart';
import 'package:church_admin/src/features/places/application/address/address_form_services.dart';
import 'package:collection/collection.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class EditPersonScreen extends ConsumerStatefulWidget {
  final PersonEditIntent intent;

  const EditPersonScreen({required this.intent, super.key});

  @override
  ConsumerState<EditPersonScreen> createState() => _EditPersonScreenState();
}

class _EditPersonScreenState extends ConsumerState<EditPersonScreen> {
  late final _form = PersonFormController(
    intent: widget.intent,
    persons: ref.read(databaseServiceProvider).persons,
    families: ref.read(databaseServiceProvider).families,
    photoUploader: FunctionsPhotoUploader(ref.read(functionsServiceProvider)),
    currentUser: ref.read(authBlocProvider).currentUserData,
    analyticsService: AnalyticsService.I,
    loggingService: LoggingService.I,
    addressServices: AddressFormServices.backedBy(
      ref.read(databaseServiceProvider),
      geocoder: ref.read(geocoderProvider),
      logging: LoggingService.I,
      analytics: AnalyticsService.I,
    ),
  );
  late final _metadata = PersonMetadataCatalog(
    ref.read(databaseServiceProvider).metadata,
    AnalyticsService.I,
  );
  late final _familyRoles = FamilyRolesCubit(
    ref.read(databaseServiceProvider).metadata.personTypes,
  );
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason>? _progressSnackBar;

  @override
  void initState() {
    super.initState();
    if (_form.savedPerson?.personType?.isFamilyAdmin != true) {
      unawaited(_familyRoles.load());
    }
    _form.saveProgress.addListener(_showSaveProgressWhileSaving);
  }

  @override
  Widget build(BuildContext context) {
    final intent = widget.intent;

    return BlocProvider.value(
      value: _familyRoles,
      child: ValueListenableBuilder<AdvancedFormState>(
        valueListenable: _form,
        builder: (_, formState, scaffold) => PopScope(
          canPop: !formState.wasModified,
          onPopInvokedWithResult: _confirmExit,
          child: scaffold ?? const SizedBox.shrink(),
        ),
        child: Scaffold(
          body: EditPersonScrollView(
            form: _form,
            metadata: _metadata,
            onImportFromContacts: () => unawaited(
              EditPersonContactsImport(
                contactsService: ref.read(contactsServiceProvider),
                phoneContacts: _form.phones,
                name: _form.identity.name,
              ).run(context),
            ),
            onChooseLocationOnMap: _chooseLocationOnMap,
            onDelete: switch (intent) {
              UpdatePerson(:final person) when person.user?.email == null =>
                _delete,
              _ => null,
            },
          ),
          floatingActionButton: EditPersonSaveButton(
            progress: _form.saveProgress,
            membershipsLoadState: _form.memberships.loadState,
            onPressed: _save,
          ),
        ),
      ),
    );
  }

  void _showSaveProgressWhileSaving() {
    switch (_form.saveProgress.value) {
      case NotSaving() || AwaitingMoveConfirmation():
        _progressSnackBar?.close();
        _progressSnackBar = null;

      case SavingPerson() || UploadingPhoto():
        _progressSnackBar ??= _replaceSnackBarsWithSaveProgress();
    }
  }

  ScaffoldFeatureController<SnackBar, SnackBarClosedReason>
  _replaceSnackBarsWithSaveProgress() {
    final messenger = ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..removeCurrentSnackBar();

    return messenger.showSnackBar(
      SnackBar(
        duration: const Duration(minutes: 30),
        content: EditPersonSaveProgressMessage(progress: _form.saveProgress),
      ),
    );
  }

  Future<Point?> _chooseLocationOnMap(BuildContext context) async {
    final withDisplayedAddress = _form.toPerson().copyWith(
      address: _form.household.address.toAddress(),
    );
    final result = await Navigator.of(context).push<Person>(
      MaterialPageRoute(
        builder: (context) => EditPersonLocationMap(
          onSaved: Navigator.of(context).pop,
          initialPerson: withDisplayedAddress,
        ),
      ),
    );

    return result?.geolocation;
  }

  Future<void> _save() async {
    final texts = Translations.of(context).people;
    final outcome = await _form.submit(
      confirmMoveOutOfSight: _confirmMoveOutOfSight,
    );
    if (!mounted) return;

    switch (outcome) {
      case PersonSaved(:final person, :final movedOutOfSight):
        _leaveAfterSave(
          person,
          message: movedOutOfSight
              ? texts.editPersonScreen.savedAndMoved
              : texts.editPersonScreen.saved,
          movedOutOfSight: movedOutOfSight,
        );

      case PersonSavedButPhotoFailed(
        :final person,
        :final movedOutOfSight,
        :final error,
        :final stackTrace,
      ):
        unawaited(
          LoggingService.I.error(
            LogRecord(
              error: error,
              stackTrace: stackTrace,
              data: {'objectType': 'Person', 'newObject': person.toJson()},
            ),
          ),
        );
        _leaveAfterSave(
          person,
          message: texts.editPersonScreen.savedWithoutPhoto,
          movedOutOfSight: movedOutOfSight,
        );

      case PersonSaveFailed(
        :final error,
        :final stackTrace,
        :final attemptedPerson,
      ):
        await LoggingService.I.showSaveErrorDialogAndReport(
          context,
          LogRecord(
            error: error,
            stackTrace: stackTrace,
            data: {
              'objectType': 'Person',
              'initialObject': _form.savedPerson?.toJson(),
              'newObject': attemptedPerson.toJson(),
            },
          ),
        );

      case MembershipsNotLoadedYet():
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              texts.edit.membershipsNotLoadedYet,
            ),
          ),
        );

      case MembershipsFailedToLoad():
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(texts.edit.membershipsFailedToLoad),
          ),
        );

      case InvalidPerson():
        _focusFirstInvalidField();

      case MoveOutOfSightDeclined() ||
          SaveAlreadyInProgress() ||
          SaveAbandonedBecauseFormWasDisposed():
        return;
    }
  }

  Future<bool> _confirmMoveOutOfSight() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => const MoveOutOfSightConfirmationDialog(),
    );

    return confirmed ?? false;
  }

  void _focusFirstInvalidField() {
    final invalidFields = _form.value.allFields
        .where((field) => field.value.isInvalid)
        .toList();
    final firstInvalidField = invalidFields.firstOrNull;
    if (firstInvalidField == null) return;

    firstInvalidField.focus();
    AnalyticsService.I.track(
      FirstInvalidFieldFocus(
        _form.toPerson(),
        invalidFieldCount: invalidFields.length,
      ),
    );
  }

  void _leaveAfterSave(
    Person person, {
    required String message,
    required bool movedOutOfSight,
  }) {
    final navigator = Navigator.of(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Expanded(
              child: Text(message, key: EditPersonScreenKeys.savedMessage),
            ),
            Icon(Symbols.done, color: Theme.of(context).primaryIconTheme.color),
          ],
        ),
      ),
    );

    if (_form.isCreate) {
      unawaited(
        ViewPersonRoute(id: person.id, person: person).pushReplacement(context),
      );

      return;
    }

    navigator.pop();
    if (movedOutOfSight) {
      WidgetsBinding.instance.addPostFrameCallback((_) => navigator.pop());
    }
  }

  Future<void> _confirmExit(bool didPop, Object? result) async {
    if (didPop) return;

    await DiscardChangesDialog.popAfterConfirmingDiscard(
      context,
      wasModified: _form.wasModified,
      editedEntity: _form.toPerson,
      result: result,
    );
  }

  Future<void> _delete() async {
    final texts = Translations.of(context).people;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final iconColor = Theme.of(context).primaryIconTheme.color;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => DeleteConfirmationDialog(
        objectName: _form.savedPerson?.name ?? '',
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      await _form.deletePerson();
    } on Exception catch (error, stackTrace) {
      if (!mounted) return;

      await LoggingService.I.showErrorDialogAndReport(
        context,
        LogRecord(
          error: error,
          stackTrace: stackTrace,
          data: {
            'objectType': 'Person',
            'initialObject': _form.savedPerson?.toJson(),
          },
        ),
      );

      return;
    }

    if (!mounted) return;

    messenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Expanded(
              child: Text(
                texts.edit.deleted,
                key: EditPersonScreenKeys.deletedMessage,
              ),
            ),
            Icon(Symbols.done, color: iconColor),
          ],
        ),
      ),
    );

    navigator.pop();
    WidgetsBinding.instance.addPostFrameCallback((_) => navigator.pop());
  }

  @override
  void dispose() {
    _progressSnackBar?.close();
    _form.saveProgress.removeListener(_showSaveProgressWhileSaving);
    _form.dispose();
    unawaited(_familyRoles.close());
    super.dispose();
  }
}

abstract final class EditPersonScreenKeys extends WidgetKeys {
  static const Key savedMessage = ValueKey((
    EditPersonScreenKeys,
    #savedMessage,
  ));
  static const Key deletedMessage = ValueKey((
    EditPersonScreenKeys,
    #deletedMessage,
  ));
}
