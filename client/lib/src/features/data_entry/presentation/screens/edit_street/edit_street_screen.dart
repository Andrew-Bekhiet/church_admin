import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/services/database_service.dart';
import 'package:church_admin/src/core/services/functions_service.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/services/theming_service.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/data_entry/application/object_edit/functions_photo_uploader.dart';
import 'package:church_admin/src/features/data_entry/application/object_edit/object_save_cubit.dart';
import 'package:church_admin/src/features/data_entry/application/street_edit/street_form_controller.dart';
import 'package:church_admin/src/features/data_entry/domain/models/area.dart';
import 'package:church_admin/src/features/data_entry/domain/models/street.dart';
import 'package:church_admin/src/features/data_entry/domain/object_edit/object_edit_error.dart';
import 'package:church_admin/src/features/data_entry/domain/street_edit/street_edit_intent.dart';
import 'package:church_admin/src/features/data_entry/presentation/screens/edit_object/edit_object_scaffold.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/form_fields/advanced_color_field.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/form_fields/advanced_date_field.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/form_fields/advanced_multi_object_selection_field.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/viewable_object_card.dart';
import 'package:church_admin/src/features/maps/domain/models/geomap_options.dart';
import 'package:church_admin/src/features/maps/presentation/widgets/edit_street_line_map.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class EditStreetScreen extends StatefulWidget {
  final StreetEditIntent intent;

  const EditStreetScreen({required this.intent, super.key});

  @override
  State<EditStreetScreen> createState() => _EditStreetScreenState();
}

class _EditStreetScreenState extends State<EditStreetScreen> {
  final User? _currentUser = AuthBloc.I.currentUserData;
  late final StreetFormController _form = StreetFormController(
    intent: widget.intent,
    areasDAO: DatabaseService.I.areas,
    currentUserId: _currentUser?.uid,
  );
  late final ObjectSaveCubit<Street> _saveCubit = ObjectSaveCubit(
    form: _form,
    dao: DatabaseService.I.streets,
    photoUploader: FunctionsPhotoUploader(FunctionsService.I),
    analyticsService: AnalyticsService.I,
  );

  @override
  Widget build(BuildContext context) {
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
            label: const Text('المكان على الخريطة'),
          ),
          AdvancedMultiObjectSelectionField<Area, ObjectEditError>(
            key: EditStreetScreenKeys.areasField,
            field: _form.areas,
            label: 'المناطق',
            translateError: ObjectEditError.messageOf,
            listController: _form.areasMatching,
            previewBuilder: (areas) => areas.isEmpty
                ? const Text('لا توجد مناطق')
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
            label: 'أخر افتقاد',
            clearable: false,
            withTime: true,
            translateError: ObjectEditError.messageOf,
          ),
          AdvancedColorField<ObjectEditError>(
            field: _form.color,
            translateError: ObjectEditError.messageOf,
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
