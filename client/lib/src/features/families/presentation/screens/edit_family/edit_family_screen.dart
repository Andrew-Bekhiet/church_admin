import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/features/contacts/application/family_roles_cubit.dart';
import 'package:church_admin/src/features/entity_kit/application/object_edit/functions_photo_uploader.dart';
import 'package:church_admin/src/features/entity_kit/application/object_edit/object_save_cubit.dart';
import 'package:church_admin/src/features/entity_kit/presentation/screens/edit_object/edit_object_scaffold.dart';
import 'package:church_admin/src/features/families/application/family_edit/family_form_controller.dart';
import 'package:church_admin/src/features/families/application/family_edit/family_relatives_cubit.dart';
import 'package:church_admin/src/features/families/domain/family_edit/family_edit_intent.dart';
import 'package:church_admin/src/features/families/domain/models/family.dart';
import 'package:church_admin/src/features/families/presentation/widgets/family/family_edit_fields.dart';
import 'package:church_admin/src/features/maps/data/models/spatial.dart';
import 'package:church_admin/src/features/maps/domain/models/geomap_options.dart';
import 'package:church_admin/src/features/maps/presentation/widgets/edit_family_location_map.dart';
import 'package:church_admin/src/features/people/application/person_edit/person_metadata_catalog.dart';
import 'package:church_admin/src/features/places/application/address/address_form_services.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/domain/out_of_sight_after_save.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class EditFamilyScreen extends ConsumerStatefulWidget {
  final FamilyEditIntent intent;

  const EditFamilyScreen({required this.intent, super.key});

  @override
  ConsumerState<EditFamilyScreen> createState() => _EditFamilyScreenState();
}

class _EditFamilyScreenState extends ConsumerState<EditFamilyScreen> {
  late final User? _currentUser = ref.read(authBlocProvider).currentUserData;
  late final PersonMetadataCatalog _metadata = PersonMetadataCatalog(
    ref.read(databaseServiceProvider).metadata,
    AnalyticsService.I,
  );
  late final FamilyFormController _form = FamilyFormController(
    intent: widget.intent,
    familiesDAO: ref.read(databaseServiceProvider).families,
    analyticsService: AnalyticsService.I,
    addressServices: AddressFormServices.backedBy(
      ref.read(databaseServiceProvider),
      geocoder: ref.read(geocoderProvider),
      logging: LoggingService.I,
      analytics: AnalyticsService.I,
    ),
    currentUserId: _currentUser?.uid,
  );
  late final ObjectSaveCubit<Family> _saveCubit = ObjectSaveCubit(
    form: _form,
    dao: ref.read(databaseServiceProvider).families,
    photoUploader: FunctionsPhotoUploader(ref.read(functionsServiceProvider)),
    analyticsService: AnalyticsService.I,
    outOfSight: OutOfSightAfterSave(_currentUser),
  );
  late final FamilyRelativesCubit _relatives = FamilyRelativesCubit(
    form: _form,
    familiesDAO: ref.read(databaseServiceProvider).families,
    logging: LoggingService.I,
  );
  late final FamilyRolesCubit _familyRoles = FamilyRolesCubit(
    ref.read(databaseServiceProvider).metadata.personTypes,
  );

  @override
  void initState() {
    super.initState();
    unawaited(_relatives.loadSavedRelatives());
    unawaited(_familyRoles.load());
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _familyRoles),
        BlocProvider.value(value: _relatives),
      ],
      child: EditObjectScaffold<Family>(
        form: _form,
        saveCubit: _saveCubit,
        canDelete: (_) => _currentUser?.canDeleteData() ?? false,
        detailsRouteOf: (family) =>
            ViewFamilyRoute(id: family.id, family: family),
        movedOutOfSightMessage: Translations.of(context)
            .families
            .edit
            .movedOutOfSight,
        fields: FamilyEditFields(
          form: _form,
          metadata: _metadata,
          onChooseLocationOnMap: _chooseLocationOnMap,
        ),
      ),
    );
  }

  Future<Point?> _chooseLocationOnMap(BuildContext context) async {
    final family = _form.toObject();
    final placed = await Navigator.of(context).push<Family>(
      MaterialPageRoute(
        builder: (context) => EditFamilyLocationMap(
          onSaved: Navigator.of(context).pop,
          initialFamily: family,
          geomapOptions: GeomapOptions(
            layers: const {GeoMapLayer.families},
            selectedFamilies: {family},
          ),
        ),
      ),
    );

    return placed?.geolocation;
  }

  @override
  void dispose() {
    unawaited(_familyRoles.close());
    unawaited(_relatives.close());
    unawaited(_saveCubit.close());
    _form.dispose();
    super.dispose();
  }
}
