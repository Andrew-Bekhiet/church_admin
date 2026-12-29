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
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_multi_object_selection_field.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_card.dart';
import 'package:church_admin/src/features/maps/domain/models/geomap_options.dart';
import 'package:church_admin/src/features/maps/presentation/widgets/edit_street_line_map.dart';
import 'package:church_admin/src/features/places/application/street_edit/street_form_controller.dart';
import 'package:church_admin/src/features/places/domain/models/area.dart';
import 'package:church_admin/src/features/places/domain/models/street.dart';
import 'package:church_admin/src/features/places/domain/street_edit/street_edit_intent.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class EditStreetScreen extends ConsumerStatefulWidget {
  final StreetEditIntent intent;

  const EditStreetScreen({required this.intent, super.key});

  @override
  ConsumerState<EditStreetScreen> createState() => _EditStreetScreenState();
}

class _EditStreetScreenState extends ConsumerState<EditStreetScreen> {
  late final User? _currentUser = ref.read(authBlocProvider).currentUserData;
  late final StreetFormController _form = StreetFormController(
    intent: widget.intent,
    areasDAO: ref.read(databaseServiceProvider).areas,
    currentUserId: _currentUser?.uid,
  );
  late final ObjectSaveCubit<Street> _saveCubit = ObjectSaveCubit(
    form: _form,
    dao: ref.read(databaseServiceProvider).streets,
    photoUploader: FunctionsPhotoUploader(ref.read(functionsServiceProvider)),
    analyticsService: AnalyticsService.I,
  );

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).places;

    return EditObjectScaffold<Street>(
      form: _form,
      saveCubit: _saveCubit,
      canDelete: (_) => _currentUser?.canDeleteData() ?? false,
      detailsRouteOf: (street) =>
          ViewStreetRoute(id: street.id, street: street),
      fields: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilledButton.tonalIcon(
            key: EditStreetScreenKeys.lineButton,
            style: Theme.of(context).filledTonalButtonStyleWorkaround,
            onPressed: () => unawaited(_drawLineOnMap()),
            icon: const Icon(Symbols.edit_location),
            label: Text(texts.placeEdit.locationOnMap),
          ),
          AdvancedMultiObjectSelectionField<Area, ObjectEditError>(
            key: EditStreetScreenKeys.areasField,
            field: _form.areas,
            label: texts.editStreet.areas,
            translateError: (error) =>
                Translations.of(context).entityKit.editError(error: error),
            listController: _form.areasMatching,
            previewBuilder: (areas) => areas.isEmpty
                ? Text(texts.editStreet.noAreas)
                : Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final area in areas) ViewableObjectCard(area),
                    ],
                  ),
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

  Future<void> _drawLineOnMap() async {
    final street = _form.toObject();
    final drawn = await Navigator.of(context).push<Street>(
      MaterialPageRoute(
        builder: (context) => EditStreetLineMap(
          onSaved: Navigator.of(context).pop,
          initialStreet: street,
          geomapOptions: GeomapOptions(
            layers: const {GeoMapLayer.streets},
            selectedStreets: {street},
          ),
        ),
      ),
    );

    if (drawn != null && !_form.isDisposed) _form.line.setValue(drawn.line);
  }

  @override
  void dispose() {
    unawaited(_saveCubit.close());
    _form.dispose();
    super.dispose();
  }
}

abstract final class EditStreetScreenKeys extends WidgetKeys {
  static const Key lineButton = ValueKey((EditStreetScreenKeys, #lineButton));
  static const Key areasField = ValueKey((EditStreetScreenKeys, #areasField));
}
