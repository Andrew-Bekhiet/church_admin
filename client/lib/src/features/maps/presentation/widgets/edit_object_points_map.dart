import 'dart:async';

import 'package:church_admin/src/core/domain/entity/viewable_with_id.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/maps/data/models/persons_geolocations_response.dart';
import 'package:church_admin/src/features/maps/data/models/spatial.dart'
    as ca
    show Polygon;
import 'package:church_admin/src/features/maps/data/models/spatial.dart'
    show Point;
import 'package:church_admin/src/features/maps/domain/models/geomap_options.dart';
import 'package:church_admin/src/features/maps/presentation/widgets/data_geomap.dart';
import 'package:church_admin/src/features/maps/presentation/widgets/edit_geomap_options_widget.dart';
import 'package:church_admin/src/features/maps/presentation/widgets/edit_object_points_map_editable_point.dart';
import 'package:church_admin/src/features/maps/presentation/widgets/map_snapping_sheet.dart';
import 'package:collection/collection.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_dragmarker/flutter_map_dragmarker.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rxdart/rxdart.dart';
import 'package:snapping_sheet_2/snapping_sheet.dart';

class EditObjectPointsMap<T extends ViewableWithID> extends StatefulWidget {
  final T initialObject;
  final GeomapOptions geomapOptions;
  final void Function(T) onSaved;

  final Stream<PersonsGeolocationsResponse?> Function(
    PersonsGeolocationsResponse?,
    Stream<T>,
  )
  overrideResponseObjects;
  final List<Point>? Function(T) getObjectPoints;
  final T Function(List<Point>, T) onModify;
  final bool closedShape;

  const EditObjectPointsMap({
    required this.geomapOptions,
    required this.initialObject,
    required this.onSaved,
    required this.overrideResponseObjects,
    required this.getObjectPoints,
    required this.onModify,
    this.closedShape = false,
    super.key,
  });

  @override
  State<EditObjectPointsMap<T>> createState() => _EditObjectPointsMap<T>();
}

class _EditObjectPointsMap<T extends ViewableWithID>
    extends State<EditObjectPointsMap<T>>
    with TickerProviderStateMixin {
  static const double _segmentMidpointFraction = 0.5;

  final _sheetScrollController = ScrollController();

  late final BehaviorSubject<T> resultObject = BehaviorSubject.seeded(
    widget.initialObject,
  );

  late final points =
      widget
          .getObjectPoints(widget.initialObject)
          ?.map((e) => LatLng(e.latitude, e.longitude))
          .toList() ??
      [];

  late final BehaviorSubject<GeomapOptions> _mapOptionsStream =
      BehaviorSubject.seeded(widget.geomapOptions);

  List<DragMarker> _markersOf(
    Point p, {
    required int i,
    required List<Point> points,
    required double markerSize,
  }) {
    final nextPoint = i == points.length - 1
        ? widget.closedShape
              ? points.first
              : null
        : points[i + 1];

    return [
      DragMarker(
        point: LatLng(p.latitude, p.longitude),
        size: Size(markerSize, markerSize),
        builder: (_, _, _) => EditObjectPointsMapEditablePoint(
          key: EditObjectPointsMapKeys.pointFor(i),
          markerSize: markerSize,
          color: resultObject.value.color,
          icon: Symbols.circle,
        ),
        onDragUpdate: (_, newPoint) => resultObject.value = widget.onModify(
          [
            ...points.map(
              (e) => e == p
                  ? Point(
                      newPoint.latitude,
                      newPoint.longitude,
                    )
                  : e,
            ),
          ],
          resultObject.value,
        ),
        onLongPress: (_) => resultObject.value = widget.onModify(
          points.where((e) => e != p).toList(),
          resultObject.value,
        ),
      ),
      DragMarker(
        point: LatLng(
          p.latitude +
              (nextPoint != null
                  ? (nextPoint.latitude - p.latitude) * _segmentMidpointFraction
                  : 0),
          p.longitude +
              (nextPoint != null
                  ? (nextPoint.longitude - p.longitude) *
                        _segmentMidpointFraction
                  : 0),
        ),
        size: Size(markerSize, markerSize),
        builder: (_, _, _) => EditObjectPointsMapEditablePoint(
          markerSize: markerSize,
          color: resultObject.value.color,
          icon: Symbols.add_circle_outline,
        ),
        onDragStart: (_, newPoint) {
          resultObject.value = widget.onModify(
            [
              ...points
                  .mapIndexed(
                    (i2, e) => i == i2
                        ? [
                            p,
                            Point(
                              newPoint.latitude,
                              newPoint.longitude,
                            ),
                          ]
                        : [e],
                  )
                  .expand((p) => p),
            ],
            resultObject.value,
          );
        },
        onDragUpdate: (_, newPoint) => resultObject.value = widget.onModify(
          [
            ...points.mapIndexed(
              (i2, e) => i + 1 == i2
                  ? Point(
                      newPoint.latitude,
                      newPoint.longitude,
                    )
                  : e,
            ),
          ],
          resultObject.value,
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).maps;

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            key: EditObjectPointsMapKeys.saveButton,
            onPressed: _save,
            icon: const Icon(Symbols.save),
            tooltip: texts.editObjectPoints.save,
          ),
        ],
        title: Text(
          texts.editObjectPoints.title(name: widget.initialObject.name),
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
          geomapOptionsStream: _mapOptionsStream,
          overrideResponseObjects: (r) =>
              widget.overrideResponseObjects(r, resultObject.stream),
          addLayers: [
            StreamBuilder<T>(
              initialData: resultObject.value,
              stream: resultObject,
              builder: (_, snapshot) {
                final points = widget.getObjectPoints(snapshot.requireData);

                const markerSize = 20.0;

                return DragMarkers(
                  markers:
                      points
                          ?.mapIndexed(
                            (i, p) => _markersOf(
                              p,
                              i: i,
                              points: points,
                              markerSize: markerSize,
                            ),
                          )
                          .expand((p) => p)
                          .toList() ??
                      [],
                );
              },
            ),
          ],
          createMapOptions: (center) => MapOptions(
            onTap: (_, latlng) {
              resultObject.value = widget.onModify(
                [
                  ...widget.getObjectPoints(resultObject.value) ?? [],
                  Point(latlng.latitude, latlng.longitude),
                ],
                resultObject.value,
              );
            },
            maxZoom: 18,
            initialZoom: 14,
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.all & ~InteractiveFlag.flingAnimation,
            ),
            initialCenter: center,
          ),
        ),
      ),
    );
  }

  void _save() {
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    final drawnPoints = widget.getObjectPoints(resultObject.value) ?? [];
    final hasTooFewPoints =
        widget.closedShape && ca.Polygon(drawnPoints).hasTooFewPoints;

    if (hasTooFewPoints) {
      messenger.showSnackBar(
        SnackBar(
          key: EditObjectPointsMapKeys.tooFewPointsMessage,
          content: Text(
            Translations.of(context).maps.editObjectPoints.tooFewPoints,
          ),
        ),
      );

      return;
    }

    widget.onSaved(resultObject.value);
  }

  @override
  void dispose() {
    unawaited(_mapOptionsStream.close());
    unawaited(resultObject.close());
    _sheetScrollController.dispose();

    super.dispose();
  }
}

abstract final class EditObjectPointsMapKeys extends WidgetKeys {
  static const Key saveButton = ValueKey((
    EditObjectPointsMapKeys,
    #saveButton,
  ));
  static const Key tooFewPointsMessage = ValueKey((
    EditObjectPointsMapKeys,
    #tooFewPointsMessage,
  ));

  static Key pointFor(int index) =>
      ValueKey((EditObjectPointsMapKeys, #pointFor, index));
}
