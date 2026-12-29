import 'dart:async';
import 'dart:math';

import 'package:align_positioned/align_positioned.dart';
import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/maps/data/models/spatial.dart'
    show Point;
import 'package:church_admin/src/features/maps/domain/models/geomap_options.dart';
import 'package:church_admin/src/features/maps/presentation/widgets/data_geomap.dart';
import 'package:church_admin/src/features/maps/presentation/widgets/edit_geomap_options_widget.dart';
import 'package:church_admin/src/features/maps/presentation/widgets/geomap_fab.dart';
import 'package:church_admin/src/features/maps/presentation/widgets/map_snapping_sheet.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rxdart/rxdart.dart';
import 'package:snapping_sheet_2/snapping_sheet.dart';
// Ignored because the package doesn't expose [SheetPositionData]
// which is needed here to keep the widgets modular
// ignore: implementation_imports
import 'package:snapping_sheet_2/src/sheet_position_data.dart';

class ViewGeodataMap extends StatefulWidget {
  final Person? initialPerson;
  final GeomapOptions initialGeomapOptions;

  const ViewGeodataMap({
    required this.initialGeomapOptions,
    this.initialPerson,
    super.key,
  });

  @override
  State<ViewGeodataMap> createState() => _ViewGeodataMapState();
}

class _ViewGeodataMapState extends State<ViewGeodataMap>
    with TickerProviderStateMixin {
  static const double _fabTravelSheetFraction = 0.5;

  final _sheetScrollController = ScrollController();

  Point? _focusedLocation;
  Alignment? _fabAlignment;
  bool _hasUserLocation = false;

  late final BehaviorSubject<GeomapOptions> _mapOptions =
      BehaviorSubject.seeded(widget.initialGeomapOptions);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    _fabAlignment = AlignmentDirectional.bottomEnd.resolve(
      Directionality.of(context),
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).maps;

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            onPressed: () {
              AnalyticsService.I.track(const MapsRefreshTap());
              setState(() {
                return;
              });
            },
            icon: const Icon(Symbols.refresh),
            tooltip: texts.viewGeodata.refreshTooltip,
          ),
        ],
        title: Text(texts.viewGeodata.title),
      ),
      body: MapSnappingSheet(
        onSheetMoved: _onSheetMoved,
        sheetBelow: SnappingSheetContent(
          draggable: (_) => true,
          childScrollController: _sheetScrollController,
          child: RepaintBoundary(
            child: StreamBuilder<GeomapOptions>(
              initialData: _mapOptions.value,
              stream: _mapOptions,
              builder: (_, snapshot) => EditGeomapOptionsWidget(
                mapOptions: snapshot.requireData,
                sheetScrollController: _sheetScrollController,
                apply: _mapOptions.add,
              ),
            ),
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(
              child: DataGeomap(
                initialPerson: widget.initialPerson,
                geomapOptionsStream: _mapOptions,
                onUserLocationChanged: (position) =>
                    _hasUserLocation = position != null,
                onTapLocation: (location) =>
                    setState(() => _focusedLocation = location),
              ),
            ),
            if (_focusedLocation case final focusedLocation?)
              AlignPositioned(
                alignment: _fabAlignment,
                moveByChildHeight: -0.5,
                child: RepaintBoundary(
                  child: GeomapFAB(
                    focusedLocation: focusedLocation,
                    hasUserLocation: _hasUserLocation,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _onSheetMoved(SheetPositionData position) {
    setState(() {
      _fabAlignment = AlignmentDirectional(
        1,
        1 -
            min(_fabTravelSheetFraction, position.relativeToSnappingPositions) /
                _fabTravelSheetFraction,
      ).resolve(Directionality.of(context));
    });
  }

  @override
  void dispose() {
    unawaited(_mapOptions.close());
    _sheetScrollController.dispose();

    super.dispose();
  }
}
