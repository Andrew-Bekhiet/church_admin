import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/domain/entity/viewable_with_id.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/features/maps/data/models/spatial.dart'
    show Point;
import 'package:church_admin/src/features/maps/domain/models/geomap_options.dart';
import 'package:church_admin/src/features/maps/domain/models/location_link_input_kind.dart';
import 'package:church_admin/src/features/maps/domain/models/location_set_method.dart';
import 'package:church_admin/src/features/maps/presentation/map_coordinates_calculator.dart';
import 'package:church_admin/src/features/maps/presentation/widgets/data_geomap.dart';
import 'package:church_admin/src/features/maps/presentation/widgets/edit_geomap_options_widget.dart';
import 'package:church_admin/src/features/maps/presentation/widgets/edit_location_actions_bar.dart';
import 'package:church_admin/src/features/maps/presentation/widgets/map_snapping_sheet.dart';
import 'package:church_admin/src/features/maps/presentation/widgets/maps_link_dialog.dart';
import 'package:church_admin/src/features/maps/presentation/widgets/object_marker_widget.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rxdart/rxdart.dart';
import 'package:snapping_sheet_2/snapping_sheet.dart';

class EditObjectLocationMap<T extends ViewableWithID>
    extends ConsumerStatefulWidget {
  final bool showSetToCurrentLocation;
  final T initialObject;
  final GeomapOptions geomapOptions;
  final void Function(T) onSaved;
  final T Function(T, Point) copyWithNewLocation;
  final Point? Function(T) getLocation;

  const EditObjectLocationMap({
    required this.geomapOptions,
    required this.initialObject,
    required this.onSaved,
    required this.copyWithNewLocation,
    required this.getLocation,
    this.showSetToCurrentLocation = false,
    super.key,
  });

  @override
  ConsumerState<EditObjectLocationMap<T>> createState() =>
      _EditObjectLocationMap<T>();
}

class _EditObjectLocationMap<T extends ViewableWithID>
    extends ConsumerState<EditObjectLocationMap<T>>
    with TickerProviderStateMixin {
  late final BehaviorSubject<T> resultObject = BehaviorSubject.seeded(
    widget.initialObject,
  );

  late final _mapOptionsStream = BehaviorSubject.seeded(widget.geomapOptions);
  final _sheetScrollController = ScrollController();
  final BehaviorSubject<Position?> _userLocationSubject =
      BehaviorSubject.seeded(null);
  Point? _mapCenter;
  LocationSetMethod? _lastSetMethod;

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).maps;

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            onPressed: _save,
            icon: const Icon(Symbols.save),
            tooltip: texts.editObjectLocation.save,
          ),
        ],
        title: Text(
          texts.editObjectLocation.title(name: widget.initialObject.name),
        ),
        bottom: EditLocationActionsBar(
          userLocation: widget.showSetToCurrentLocation
              ? _userLocationSubject
              : null,
          onUseCurrentLocation: (position) => _setLocation(
            Point(position.latitude, position.longitude),
            LocationSetMethod.current,
          ),
          onPickFromMapsLink: () async {
            final location = await _getLocationFromGMapsLinkWithProgress();

            if (location == null) return;

            _setLocation(location, LocationSetMethod.link);
          },
        ),
      ),
      body: MapSnappingSheet(
        sheetBelow: SnappingSheetContent(
          draggable: (_) => true,
          childScrollController: _sheetScrollController,
          child: StreamBuilder<GeomapOptions>(
            initialData: _mapOptionsStream.value,
            stream: _mapOptionsStream,
            builder: (_, snapshot) {
              return EditGeomapOptionsWidget(
                mapOptions: snapshot.requireData,
                sheetScrollController: _sheetScrollController,
                apply: _mapOptionsStream.add,
              );
            },
          ),
        ),
        child: DataGeomap(
          initialPerson: widget.initialObject is Person
              ? widget.initialObject as Person
              : null,
          onUserLocationChanged: _userLocationSubject.add,
          geomapOptionsStream: _mapOptionsStream,
          addLayers: [
            StreamBuilder<T>(
              initialData: resultObject.value,
              stream: resultObject,
              builder: (_, snapshot) {
                final geolocation = widget.getLocation(snapshot.requireData);

                return MarkerLayer(
                  rotate: true,
                  markers: [
                    if (geolocation != null)
                      markerFromPoint(
                        geolocation,
                        ObjectMarkerWidget(
                          object: snapshot.requireData,
                          isFocused: true,
                          enableTap: false,
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
          createMapOptions: (center) => MapOptions(
            onTap: (_, point) => _setLocation(
              Point(point.latitude, point.longitude),
              LocationSetMethod.tap,
            ),
            maxZoom: 18,
            initialZoom: 14,
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.all & ~InteractiveFlag.flingAnimation,
            ),
            initialCenter: center,
            onMapReady: () =>
                _mapCenter ??= Point(center.latitude, center.longitude),
            onPositionChanged: (camera, _) => _mapCenter = Point(
              camera.center.latitude,
              camera.center.longitude,
            ),
          ),
        ),
      ),
    );
  }

  void _setLocation(Point location, LocationSetMethod method) {
    _lastSetMethod = method;
    AnalyticsService.I.track(LocationSet(resultObject.value, method));
    resultObject.value = widget.copyWithNewLocation(
      resultObject.value,
      location,
    );
  }

  void _save() {
    AnalyticsService.I.track(
      switch (_lastSetMethod) {
        final lastSetMethod? => LocationSaveWithChange(
          resultObject.value,
          lastSetMethod,
        ),
        null => LocationSaveWithoutChange(resultObject.value),
      },
    );
    widget.onSaved(resultObject.value);
  }

  Future<Point?> _getLocationFromGMapsLinkWithProgress() async {
    final texts = Translations.of(context).maps;
    final scaffoldMessenger = ScaffoldMessenger.of(context);

    final locationParsingService = ref.read(locationParsingServiceProvider);
    final dialogResult = await showDialog<MapsLinkDialogResult>(
      context: context,
      builder: (_) => MapsLinkDialog(
        onClipboardLinkShow: (inputKind) => AnalyticsService.I.track(
          LocationClipboardLinkShow(resultObject.value, inputKind),
        ),
      ),
    );

    if (dialogResult == null) return null;
    final result = dialogResult.link;

    scaffoldMessenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Expanded(child: Text(texts.editObjectLocation.loadingLocation)),
            const CircularProgressIndicator(color: Colors.white),
          ],
        ),
      ),
    );

    final locationResult = Uri.tryParse(result) != null
        ? await locationParsingService.maybeParseLocationUri(
            Uri.parse(result),
            reference: widget.getLocation(resultObject.value) ?? _mapCenter,
          )
        : null;

    scaffoldMessenger.hideCurrentSnackBar();
    AnalyticsService.I.track(
      LocationLinkParse(
        resultObject.value,
        inputKind: LocationLinkInputKind.of(result),
        isPrefilledFromClipboard: dialogResult.isPrefilledFromClipboard,
        isSuccess: locationResult != null,
      ),
    );

    if (locationResult == null) {
      scaffoldMessenger.showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Expanded(child: Text(texts.editObjectLocation.locationNotFound)),
              const Icon(Symbols.error, color: Colors.red),
            ],
          ),
        ),
      );
    } else {
      scaffoldMessenger.showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Expanded(child: Text(texts.editObjectLocation.locationFound)),
              const Icon(Symbols.check, color: Colors.green),
            ],
          ),
        ),
      );
    }

    return locationResult;
  }

  @override
  void dispose() {
    unawaited(_mapOptionsStream.close());
    unawaited(_userLocationSubject.close());
    unawaited(resultObject.close());
    _sheetScrollController.dispose();

    super.dispose();
  }
}
