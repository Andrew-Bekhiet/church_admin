import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/tappable_form_field.dart';
import 'package:church_admin/src/features/maps/data/models/persons_geolocations_response.dart';
import 'package:church_admin/src/features/maps/data/models/spatial.dart';
import 'package:church_admin/src/features/maps/domain/models/geomap_options.dart';
import 'package:church_admin/src/features/maps/presentation/widgets/edit_object_points_map.dart';
import 'package:church_admin/src/features/places/domain/models/area.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

class SelectPolygon extends ConsumerWidget {
  final Polygon? initialValue;
  final void Function(Polygon? value) onValueChanged;

  const SelectPolygon({
    required this.initialValue,
    required this.onValueChanged,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Translations.of(context).advancedSearch;
    final viewableObjectService = ref.read(viewableObjectServiceProvider);

    return TappableFormField<Polygon?>(
      onTap: (state) async {
        final initialArea = Area(
          id: Namespace.nil.value,
          name: '',
          bounds: state.value,
          color: Theme.of(state.context).colorScheme.primary,
        );

        final newArea = await Navigator.of(context).push<Area?>(
          MaterialPageRoute(
            builder: (context) {
              return EditObjectPointsMap<Area>(
                initialObject: initialArea,
                getObjectPoints: (p0) => p0.bounds?.coordinates,
                overrideResponseObjects: (response, areaStream) {
                  return areaStream.map(
                    (value) => (response ?? const PersonsGeolocationsResponse())
                        .copyWith(areas: {value}),
                  );
                },
                onModify: (newCoords, resultArea) =>
                    resultArea.copyWith(bounds: Polygon(newCoords)),
                onSaved: Navigator.of(context).pop,
                closedShape: true,
                geomapOptions: GeomapOptions(
                  layers: const {GeoMapLayer.areas},
                  selectedAreas: {initialArea},
                ),
              );
            },
          ),
        );

        if (newArea != null) {
          state.didChange(newArea.bounds);
          onValueChanged(newArea.bounds);
        }
      },
      decoration: (_, _) => InputDecoration(
        prefixIcon: Icon(viewableObjectService.getDefaultIconFor<Area>()),
      ),
      initialValue: initialValue,
      builder: (_, state) => state.value != null
          ? ListTile(title: Text(texts.polygon.areaOnMap))
          : null,
    );
  }
}
