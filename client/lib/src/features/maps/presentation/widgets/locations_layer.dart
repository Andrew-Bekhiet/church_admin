import 'dart:async';

import 'package:church_admin/src/features/data_entry/domain/models/viewable.dart';
import 'package:church_admin/src/features/maps/data/models/spatial.dart'
    show Point;
import 'package:church_admin/src/features/maps/presentation/map_coordinates_calculator.dart';
import 'package:church_admin/src/features/maps/presentation/widgets/clustered_marker_layer.dart';
import 'package:church_admin/src/features/maps/presentation/widgets/object_marker_widget.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

class LocationsLayer<T extends Viewable> extends StatefulWidget {
  final Set<T> objects;
  final Point? currentFocusedLocation;
  final Point? Function(T) getLocation;
  final void Function(T, Point)? afterTap;

  const LocationsLayer({
    required this.objects,
    required this.getLocation,
    this.afterTap,
    this.currentFocusedLocation,
    super.key,
  });

  @override
  State<LocationsLayer<T>> createState() => _LocationsLayerState();
}

class _LocationsLayerState<T extends Viewable> extends State<LocationsLayer<T>>
    with TickerProviderStateMixin {
  static const _tapRecencyDuration = Duration(seconds: 5);

  Set<Point> _recentlyTappedLocations = {};

  ({T? focusedObject, List<Marker> markers}) _splitFocusedObjectFromMarkers() {
    return widget.objects
        .map((o) => (object: o, location: widget.getLocation(o)))
        .fold(
          (markers: [], focusedObject: null),
          (acc, element) {
            final (:object, :location) = element;
            if (location == null) return acc;

            final isFocused = widget.currentFocusedLocation == location;

            return (
              markers: [
                ...acc.markers,
                if (!isFocused)
                  _makeMarkerFromPoint(
                    isFocused: false,
                    location: location,
                    object: object,
                  ),
              ],
              focusedObject: isFocused ? object : acc.focusedObject,
            );
          },
        );
  }

  @override
  Widget build(BuildContext context) {
    final (:T? focusedObject, :List<Marker> markers) =
        _splitFocusedObjectFromMarkers();

    return ClusteredMarkerLayer(
      markers: markers,
      focusedMarker: switch ((focusedObject, widget.currentFocusedLocation)) {
        (final object?, final location?) => _makeMarkerFromPoint(
          isFocused: true,
          location: location,
          object: object,
        ),
        _ => null,
      },
    );
  }

  Marker _makeMarkerFromPoint({
    required Point location,
    required bool isFocused,
    required T object,
  }) {
    return markerFromPoint(
      location,
      ObjectMarkerWidget(
        isFocused: isFocused,
        enableTap: !_recentlyTappedLocations.contains(location),
        object: object,
        afterTap: () async {
          _recentlyTappedLocations = _recentlyTappedLocations.union({location});

          unawaited(
            _animatedMapMove(
              LatLng(location.latitude, location.longitude),
            ),
          );

          widget.afterTap?.call(object, location);

          await Future<void>.delayed(_tapRecencyDuration);

          if (!mounted) return;

          setState(() {
            _recentlyTappedLocations = _recentlyTappedLocations.difference({
              location,
            });
          });
        },
      ),
    );
  }

  Future<void> _animatedMapMove(LatLng destLocation) async {
    final mapController = MapController.of(context);
    final mapCamera = mapController.camera;

    final destZoom = mapCamera.zoom;

    final latTween = Tween<double>(
      begin: mapCamera.center.latitude,
      end: destLocation.latitude,
    );
    final lngTween = Tween<double>(
      begin: mapCamera.center.longitude,
      end: destLocation.longitude,
    );
    final zoomTween = Tween<double>(begin: mapCamera.zoom, end: destZoom);

    final animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    final Animation<double> animation = CurvedAnimation(
      parent: animationController,
      curve: Curves.fastOutSlowIn,
    );

    void animationListener() {
      mapController.move(
        LatLng(latTween.evaluate(animation), lngTween.evaluate(animation)),
        zoomTween.evaluate(animation),
      );
    }

    animationController.addListener(animationListener);

    await animationController.forward();
    animationController
      ..removeListener(animationListener)
      ..dispose();
  }
}
