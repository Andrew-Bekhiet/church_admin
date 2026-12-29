import 'dart:async';

import 'package:async/async.dart';
import 'package:church_admin/church_admin.dart' hide Polygon;
import 'package:church_admin/src/features/maps/presentation/widgets/areas_layer.dart';
import 'package:church_admin/src/features/maps/presentation/widgets/locations_layer.dart';
import 'package:church_admin/src/features/maps/presentation/widgets/streets_layer.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_location_marker/flutter_map_location_marker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:rxdart/rxdart.dart';

part 'map_stream_response.dart';

class DataGeomap extends StatefulWidget {
  final Person? initialPerson;
  final ValueStream<GeomapOptions> geomapOptionsStream;
  final List<Widget> addLayers;

  final bool showUserLocation;
  final void Function(Point?)? onTapLocation;
  final MapOptions Function(LatLng)? createMapOptions;
  final Stream<PersonsGeolocationsResponse?> Function(
    PersonsGeolocationsResponse?,
  )?
  overrideResponseObjects;
  final void Function(Position?)? onUserLocationChanged;

  const DataGeomap({
    required this.geomapOptionsStream,
    this.addLayers = const [],
    this.showUserLocation = true,
    this.initialPerson,
    this.createMapOptions,
    this.overrideResponseObjects,
    this.onUserLocationChanged,
    this.onTapLocation,
    super.key,
  });

  @override
  State<DataGeomap> createState() => DataGeomapState();
}

class DataGeomapState extends State<DataGeomap> {
  final _locationMemoizer = AsyncMemoizer<Position?>();

  late final Stream<_MapStreamResponse> _stream = Rx.combineLatest2(
    _getUserLocationStream(),
    _getObjectsLocationsStream(),
    _MapStreamResponse.new,
  );

  late final _userLocationStream = const LocationMarkerDataStreamFactory()
      .fromGeolocatorPositionStream();
  late final _userLocationHeadingStream =
      const LocationMarkerDataStreamFactory().fromRotationSensorHeadingStream();

  Point? _currentFocusedLocation;

  GeomapOptions get _currentMapOptions => widget.geomapOptionsStream.value;

  String get packageName => globalProviderContainer
      .read(packageInfoPluginProvider)
      .requireValue
      .packageName;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<_MapStreamResponse>(
      initialData: _MapStreamResponse(
        null,
        widget.initialPerson != null
            ? PersonsGeolocationsResponse(
                persons: {widget.initialPerson!},
                streets: _currentMapOptions.selectedStreets,
                families: _currentMapOptions.selectedFamilies,
                stores: _currentMapOptions.selectedStores,
                areas: _currentMapOptions.selectedAreas,
              )
            : PersonsGeolocationsResponse(
                streets: _currentMapOptions.selectedStreets,
                families: _currentMapOptions.selectedFamilies,
                stores: _currentMapOptions.selectedStores,
                areas: _currentMapOptions.selectedAreas,
              ),
      ),
      stream: _stream,
      builder: (context, data) {
        final locationsData = data.requireData.personsGeolocationsResponse;

        if (locationsData == null) {
          return const Center(child: CircularProgressIndicator());
        }

        final currentLocation = data.requireData.location;

        final PersonsGeolocationsResponse(
          :areas,
          :streets,
          :families,
          :stores,
          :persons,
        ) = locationsData;

        return FlutterMap(
          options: _getMapOptions(
            currentLocation: currentLocation,
            areas: areas,
            streets: streets,
            families: families,
            stores: stores,
            persons: persons,
          ),
          children: [
            TileLayer(
              tileProvider: NetworkTileProvider(
                cachingProvider: BuiltInMapCachingProvider.getOrCreateInstance(
                  overrideFreshAge: const Duration(days: 30),
                ),
              ),
              evictErrorTileStrategy:
                  EvictErrorTileStrategy.notVisibleRespectMargin,
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName:
                  '${packageName.isEmpty ? 'com.AndroidQuartz.church_admin' : packageName}'
                  ': ${CurrentPlatformService.I.effectiveValue.name}',
            ),
            if (_currentMapOptions.layers.contains(GeoMapLayer.areas))
              AreasLayer(areas: areas),
            if (_currentMapOptions.layers.contains(GeoMapLayer.streets))
              StreetsLayer(streets: streets),
            if (currentLocation != null)
              CurrentLocationLayer(
                positionStream: _userLocationStream,
                headingStream: _userLocationHeadingStream,
              ),
            if (_currentMapOptions.layers.intersection({
              GeoMapLayer.stores,
              GeoMapLayer.families,
              GeoMapLayer.persons,
            }).isNotEmpty)
              LocationsLayer(
                objects: {
                  if (_currentMapOptions.layers.contains(GeoMapLayer.stores))
                    ...stores,
                  if (_currentMapOptions.layers.contains(GeoMapLayer.families))
                    ...families,
                  if (_currentMapOptions.layers.contains(GeoMapLayer.persons))
                    ...persons,
                },
                getLocation: (o) {
                  switch (o) {
                    case Person(:final geolocation):
                      return geolocation;
                    case Store(:final geolocation):
                      return geolocation;
                    case Family(:final geolocation):
                      return geolocation;
                  }

                  return null;
                },
                currentFocusedLocation: _currentFocusedLocation,
                afterTap: (_, location) => _onTapLocation(location),
              ),
            DefaultTextStyle(
              style:
                  Theme.of(context).textTheme.bodySmall ??
                  const TextStyle(fontSize: 12),
              child: SimpleAttributionWidget(
                alignment: Alignment.topLeft,
                source: const Text('OpenStreetMap'),
                onTap: () => globalProviderContainer
                    .read(launcherServiceProvider)
                    .launchUrl(
                      Uri.parse('https://openstreetmap.org/copyright'),
                    ),
              ),
            ),
            ...widget.addLayers,
          ],
        );
      },
    );
  }

  void _onTapLocation(Point? location) {
    widget.onTapLocation?.call(location);
    setState(() => _currentFocusedLocation = location);
  }

  MapOptions _getMapOptions({
    required Set<Area> areas,
    required Set<Street> streets,
    required Set<Family> families,
    required Set<Store> stores,
    required Set<Person> persons,
    Position? currentLocation,
  }) {
    final center = getMapCenter(
      userLocation: currentLocation,
      areas: areas,
      streets: streets,
      families: families,
      stores: stores,
      persons: persons,
    );

    return widget.createMapOptions?.call(center) ??
        MapOptions(
          onTap: (pos, point) => _onTapLocation(null),
          maxZoom: 18,
          initialZoom: 14,
          interactionOptions: const InteractionOptions(
            flags: InteractiveFlag.all & ~InteractiveFlag.flingAnimation,
          ),
          initialCenter: center,
        );
  }

  Stream<Position?> _getUserLocationStream() {
    return _locationMemoizer
        .runOnce(_requestAndGetLocation)
        .asStream()
        .startWith(null)
        .map((event) {
          widget.onUserLocationChanged?.call(event);

          return event;
        });
  }

  Future<Position?> _requestAndGetLocation() async {
    if (!widget.showUserLocation) return null;

    final permissionStatus = await Permission.locationWhenInUse.request();
    final isLocationServiceEnabled =
        await Geolocator.isLocationServiceEnabled();
    if (isLocationServiceEnabled &&
        (permissionStatus == PermissionStatus.granted ||
            permissionStatus == PermissionStatus.limited)) {
      return Geolocator.getCurrentPosition();
    }

    return null;
  }

  Stream<PersonsGeolocationsResponse?> _getObjectsLocationsStream() {
    return widget.overrideResponseObjects != null
        ? widget.geomapOptionsStream
              .asyncMap(_getPersonsLocations)
              .switchMap(widget.overrideResponseObjects!)
        : widget.geomapOptionsStream.asyncMap(_getPersonsLocations);
  }

  Future<PersonsGeolocationsResponse?> _getPersonsLocations(
    GeomapOptions options,
  ) {
    return DatabaseService.I.persons.personsGeolocations(
      personId:
          options.selectedAreas.isEmpty &&
              options.selectedStreets.isEmpty &&
              options.selectedFamilies.isEmpty &&
              options.selectedClasses.isEmpty &&
              options.selectedGroups.isEmpty &&
              options.selectedServices.isEmpty
          ? widget.initialPerson?.id
          : null,
      getAreas: options.layers.contains(GeoMapLayer.areas),
      getFamilies: options.layers.contains(GeoMapLayer.families),
      getStreets: options.layers.contains(GeoMapLayer.streets),
      getPersons: options.layers.contains(GeoMapLayer.persons),
      getStores: options.layers.contains(GeoMapLayer.stores),
      areasIds: options.selectedAreas.map((e) => e.id.toUuid()).toList(),
      streetsIds: options.selectedStreets.map((e) => e.id.toUuid()).toList(),
      familiesIds: options.selectedFamilies.map((e) => e.id.toUuid()).toList(),
      storesIds: options.selectedStores.map((e) => e.id.toUuid()).toList(),
      classesIds: options.selectedClasses.map((e) => e.id.toUuid()).toList(),
      servicesIds: options.selectedServices.map((e) => e.id.toUuid()).toList(),
      groupsIds: options.selectedGroups.map((e) => e.id.toUuid()).toList(),
    );
  }
}
