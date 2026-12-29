import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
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
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_single_object_selection_field.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/object_selection_preview.dart';
import 'package:church_admin/src/features/families/domain/models/family.dart';
import 'package:church_admin/src/features/maps/data/models/spatial.dart';
import 'package:church_admin/src/features/maps/domain/models/geomap_options.dart';
import 'package:church_admin/src/features/maps/presentation/widgets/edit_store_location_map.dart';
import 'package:church_admin/src/features/places/application/address/address_form_services.dart';
import 'package:church_admin/src/features/places/application/store_edit/store_form_controller.dart';
import 'package:church_admin/src/features/places/domain/models/store.dart';
import 'package:church_admin/src/features/places/domain/store_edit/store_edit_intent.dart';
import 'package:church_admin/src/features/places/presentation/widgets/address/address_form_section.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/domain/out_of_sight_after_save.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class EditStoreScreen extends ConsumerStatefulWidget {
  final StoreEditIntent intent;

  const EditStoreScreen({required this.intent, super.key});

  @override
  ConsumerState<EditStoreScreen> createState() => _EditStoreScreenState();
}

class _EditStoreScreenState extends ConsumerState<EditStoreScreen> {
  late final User? _currentUser = ref.read(authBlocProvider).currentUserData;
  late final StoreFormController _form = StoreFormController(
    intent: widget.intent,
    familiesDAO: ref.read(databaseServiceProvider).families,
    addressServices: AddressFormServices.backedBy(
      ref.read(databaseServiceProvider),
      geocoder: ref.read(geocoderProvider),
      logging: LoggingService.I,
      analytics: AnalyticsService.I,
    ),
    currentUserId: _currentUser?.uid,
  );
  late final ObjectSaveCubit<Store> _saveCubit = ObjectSaveCubit(
    form: _form,
    dao: ref.read(databaseServiceProvider).stores,
    photoUploader: FunctionsPhotoUploader(ref.read(functionsServiceProvider)),
    analyticsService: AnalyticsService.I,
    outOfSight: OutOfSightAfterSave(_currentUser),
  );

  @override
  Widget build(BuildContext context) {
    return EditObjectScaffold<Store>(
      form: _form,
      saveCubit: _saveCubit,
      canDelete: (_) => _currentUser?.canDeleteData() ?? false,
      detailsRouteOf: (store) => ViewStoreRoute(id: store.id, store: store),
      movedOutOfSightMessage: Translations.of(context)
          .places
          .editStore
          .movedOutOfSight,
      fields: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AddressFormSection(
            form: _form.address,
            onChooseLocationOnMap: _chooseLocationOnMap,
          ),
          AdvancedSingleObjectSelectionField<Family, ObjectEditError>(
            key: EditStoreScreenKeys.familyField,
            field: _form.family,
            label: Translations.of(context).places.editStore.responsibleFamily,
            translateError: (error) =>
                Translations.of(context).entityKit.editError(error: error),
            listController: _form.familiesMatching,
            errorMaxLines: 2,
            previewBuilder: ObjectSelectionPreview.new,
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

  Future<Point?> _chooseLocationOnMap(BuildContext context) async {
    final store = _form.toObject();
    final placed = await Navigator.of(context).push<Store>(
      MaterialPageRoute(
        builder: (context) => EditStoreLocationMap(
          onSaved: Navigator.of(context).pop,
          initialStore: store,
          geomapOptions: GeomapOptions(
            layers: const {GeoMapLayer.stores},
            selectedStores: {store},
          ),
        ),
      ),
    );

    return placed?.geolocation;
  }

  @override
  void dispose() {
    unawaited(_saveCubit.close());
    _form.dispose();
    super.dispose();
  }
}

abstract final class EditStoreScreenKeys extends WidgetKeys {
  static const Key familyField = ValueKey((EditStoreScreenKeys, #familyField));
}
