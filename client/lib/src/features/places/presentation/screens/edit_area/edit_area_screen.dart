import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/services/theming_service.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/application/object_edit/functions_photo_uploader.dart';
import 'package:church_admin/src/features/entity_kit/application/object_edit/object_save_cubit.dart';
import 'package:church_admin/src/features/entity_kit/domain/object_edit/object_edit_error.dart';
import 'package:church_admin/src/features/entity_kit/presentation/screens/edit_object/edit_object_scaffold.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_color_field.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_date_field.dart';
import 'package:church_admin/src/features/maps/domain/models/geomap_options.dart';
import 'package:church_admin/src/features/maps/presentation/widgets/edit_area_polygon_map.dart';
import 'package:church_admin/src/features/places/application/area_edit/area_form_controller.dart';
import 'package:church_admin/src/features/places/domain/area_edit/area_edit_intent.dart';
import 'package:church_admin/src/features/places/domain/models/area.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class EditAreaScreen extends ConsumerStatefulWidget {
  final AreaEditIntent intent;

  const EditAreaScreen({required this.intent, super.key});

  @override
  ConsumerState<EditAreaScreen> createState() => _EditAreaScreenState();
}

class _EditAreaScreenState extends ConsumerState<EditAreaScreen> {
  late final User? _currentUser = ref.read(authBlocProvider).currentUserData;
  late final AreaFormController _form = AreaFormController(
    intent: widget.intent,
    currentUserId: _currentUser?.uid,
  );
  late final ObjectSaveCubit<Area> _saveCubit = ObjectSaveCubit(
    form: _form,
    dao: ref.read(databaseServiceProvider).areas,
    photoUploader: FunctionsPhotoUploader(ref.read(functionsServiceProvider)),
    analyticsService: AnalyticsService.I,
  );

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).places;

    return EditObjectScaffold<Area>(
      form: _form,
      saveCubit: _saveCubit,
      canDelete: (_) => _currentUser?.canDeleteData() ?? false,
      detailsRouteOf: (area) => ViewAreaRoute(id: area.id, area: area),
      fields: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilledButton.tonalIcon(
            key: EditAreaScreenKeys.boundsButton,
            style: Theme.of(context).filledTonalButtonStyleWorkaround,
            onPressed: () => unawaited(_drawBoundsOnMap()),
            icon: const Icon(Symbols.edit_location),
            label: Text(texts.placeEdit.locationOnMap),
          ),
          AdvancedDateField<ObjectEditError>(
            field: _form.lastVisit,
            label: texts.placeDetails.lastVisit,
            clearable: false,
            withTime: true,
            translateError: (error) =>
                Translations.of(context).entityKit.editError(error: error),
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

  Future<void> _drawBoundsOnMap() async {
    final area = _form.toObject();
    final drawn = await Navigator.of(context).push<Area>(
      MaterialPageRoute(
        builder: (context) => EditAreaPolygonMap(
          onSaved: Navigator.of(context).pop,
          initialArea: area,
          geomapOptions: GeomapOptions(
            layers: const {GeoMapLayer.areas},
            selectedAreas: {area},
          ),
        ),
      ),
    );

    if (drawn != null && !_form.isDisposed) _form.bounds.setValue(drawn.bounds);
  }

  @override
  void dispose() {
    unawaited(_saveCubit.close());
    _form.dispose();
    super.dispose();
  }
}

abstract final class EditAreaScreenKeys extends WidgetKeys {
  static const Key boundsButton = ValueKey((EditAreaScreenKeys, #boundsButton));
}
