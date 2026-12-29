import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/families/domain/models/family.dart';
import 'package:church_admin/src/features/meetings/domain/models/class.dart';
import 'package:church_admin/src/features/meetings/domain/models/group.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/places/domain/models/area.dart';
import 'package:church_admin/src/features/places/domain/models/store.dart';
import 'package:church_admin/src/features/places/domain/models/street.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'geomap_options.freezed.dart';
part 'geomap_options.g.dart';

@freezed
@JsonSerializable()
class GeomapOptions with _$GeomapOptions {
  final Set<GeoMapLayer> layers;
  final Set<Area> selectedAreas;
  final Set<Street> selectedStreets;
  final Set<Family> selectedFamilies;
  final Set<Store> selectedStores;
  final Set<Service> selectedServices;
  final Set<Class> selectedClasses;
  final Set<Group> selectedGroups;

  GeomapOptions({
    this.layers = const {
      GeoMapLayer.areas,
      GeoMapLayer.streets,
      GeoMapLayer.families,
      GeoMapLayer.persons,
    },
    this.selectedAreas = const {},
    this.selectedStreets = const {},
    this.selectedFamilies = const {},
    this.selectedStores = const {},
    this.selectedServices = const {},
    this.selectedClasses = const {},
    this.selectedGroups = const {},
  }) : assert(layers.isNotEmpty, 'there must be at least one layer');

  factory GeomapOptions.fromJson(Map<String, Object?> json) =>
      _$GeomapOptionsFromJson(json);

  Map<String, dynamic> toJson() => _$GeomapOptionsToJson(this);
}

enum GeoMapLayer {
  areas,
  streets,
  families,
  stores,
  persons;

  String get label => t.maps.optionsSheet.layer(layer: this);
}
