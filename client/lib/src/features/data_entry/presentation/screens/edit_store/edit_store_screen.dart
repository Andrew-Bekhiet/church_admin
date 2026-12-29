import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/services/database_service.dart';
import 'package:church_admin/src/core/services/functions_service.dart';
import 'package:church_admin/src/core/services/geocoding/geocoder.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/data_entry/application/address/address_form_services.dart';
import 'package:church_admin/src/features/data_entry/application/store_edit/store_form_controller.dart';
import 'package:church_admin/src/features/data_entry/domain/models/family.dart';
import 'package:church_admin/src/features/data_entry/domain/models/store.dart';
import 'package:church_admin/src/features/data_entry/domain/out_of_sight_after_save.dart';
import 'package:church_admin/src/features/data_entry/domain/store_edit/store_edit_intent.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/address/address_form_section.dart';
import 'package:church_admin/src/features/entity_kit/application/object_edit/functions_photo_uploader.dart';
import 'package:church_admin/src/features/entity_kit/application/object_edit/object_save_cubit.dart';
import 'package:church_admin/src/features/entity_kit/domain/object_edit/object_edit_error.dart';
import 'package:church_admin/src/features/entity_kit/presentation/screens/edit_object/edit_object_scaffold.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_color_field.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_single_object_selection_field.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/object_selection_preview.dart';
import 'package:church_admin/src/features/maps/data/models/spatial.dart';
import 'package:church_admin/src/features/maps/domain/models/geomap_options.dart';
import 'package:church_admin/src/features/maps/presentation/widgets/edit_store_location_map.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:material_ui/material_ui.dart';

class EditStoreScreen extends StatefulWidget {
  static const String movedOutOfSightMessage = 'تم نقل المتجر';

  final StoreEditIntent intent;

  const EditStoreScreen({required this.intent, super.key});

  @override
  State<EditStoreScreen> createState() => _EditStoreScreenState();
}

class _EditStoreScreenState extends State<EditStoreScreen> {
  final User? _currentUser = AuthBloc.I.currentUserData;
  late final StoreFormController _form = StoreFormController(
    intent: widget.intent,
    familiesDAO: DatabaseService.I.families,
    addressServices: AddressFormServices.backedBy(
      DatabaseService.I,
      geocoder: Geocoder.I,
      logging: LoggingService.I,
      analytics: AnalyticsService.I,
    ),
    currentUserId: _currentUser?.uid,
  );
  late final ObjectSaveCubit<Store> _saveCubit = ObjectSaveCubit(
    form: _form,
    dao: DatabaseService.I.stores,
    photoUploader: FunctionsPhotoUploader(FunctionsService.I),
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
      movedOutOfSightMessage: EditStoreScreen.movedOutOfSightMessage,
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
            label: 'العائلة المسؤولة',
            translateError: ObjectEditError.messageOf,
            listController: _form.familiesMatching,
            errorMaxLines: 2,
            previewBuilder: ObjectSelectionPreview.new,
          ),
          AdvancedColorField<ObjectEditError>(
            field: _form.color,
            translateError: ObjectEditError.messageOf,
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
