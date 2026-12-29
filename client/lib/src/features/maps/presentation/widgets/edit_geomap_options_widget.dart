import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream.dart';
import 'package:church_admin/src/core/domain/entity/viewable_with_id.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/widgets/title_search_field.dart';
import 'package:church_admin/src/features/entity_kit/application/list_selection/list_selection_cubit.dart';
import 'package:church_admin/src/features/entity_kit/application/list_selection/list_selection_state.dart';
import 'package:church_admin/src/features/entity_kit/application/viewable_object_list_controller.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/analytics_entity_type.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/select_all_or_none_button.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_list.dart';
import 'package:church_admin/src/features/families/domain/models/family.dart';
import 'package:church_admin/src/features/maps/domain/models/geomap_options.dart';
import 'package:church_admin/src/features/maps/presentation/widgets/geomap_options_data_selection_tile.dart';
import 'package:church_admin/src/features/meetings/domain/models/class.dart';
import 'package:church_admin/src/features/meetings/domain/models/group.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/places/domain/models/area.dart';
import 'package:church_admin/src/features/places/domain/models/store.dart';
import 'package:church_admin/src/features/places/domain/models/street.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rxdart/rxdart.dart';

class EditGeomapOptionsWidget extends ConsumerStatefulWidget {
  final GeomapOptions mapOptions;
  final ScrollController sheetScrollController;
  final void Function(GeomapOptions) apply;
  const EditGeomapOptionsWidget({
    required this.mapOptions,
    required this.sheetScrollController,
    required this.apply,
    super.key,
  });

  @override
  ConsumerState<EditGeomapOptionsWidget> createState() =>
      EditGeomapOptionsWidgetState();
}

class EditGeomapOptionsWidgetState
    extends ConsumerState<EditGeomapOptionsWidget> {
  late GeomapOptions stagingMapOptions = widget.mapOptions.copyWith();

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).maps;

    return ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: ListView(
        controller: widget.sheetScrollController,
        shrinkWrap: true,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  texts.optionsSheet.title,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              OutlinedButton.icon(
                onPressed: stagingMapOptions != widget.mapOptions
                    ? _apply
                    : null,
                icon: const Icon(Symbols.done),
                label: Text(texts.optionsSheet.apply),
              ),
              const SizedBox(width: 20),
            ],
          ),
          ListTile(
            title: Text(
              texts.optionsSheet.dataSection,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            subtitle: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GeomapOptionsDataSelectionTile(
                  title: texts.optionsSheet.areas,
                  selected: stagingMapOptions.selectedAreas,
                  onSelect: _selectAreas,
                ),
                GeomapOptionsDataSelectionTile(
                  title: texts.optionsSheet.streets,
                  selected: stagingMapOptions.selectedStreets,
                  onSelect: _selectStreets,
                ),
                GeomapOptionsDataSelectionTile(
                  title: texts.optionsSheet.families,
                  selected: stagingMapOptions.selectedFamilies,
                  onSelect: _selectFamilies,
                ),
                GeomapOptionsDataSelectionTile(
                  title: texts.optionsSheet.stores,
                  selected: stagingMapOptions.selectedStores,
                  onSelect: _selectStores,
                ),
                const Divider(thickness: 1),
                GeomapOptionsDataSelectionTile(
                  title: texts.optionsSheet.services,
                  selected: stagingMapOptions.selectedServices,
                  onSelect: _selectServices,
                ),
                GeomapOptionsDataSelectionTile(
                  title: texts.optionsSheet.classes,
                  selected: stagingMapOptions.selectedClasses,
                  onSelect: _selectClasses,
                ),
                GeomapOptionsDataSelectionTile(
                  title: texts.optionsSheet.groups,
                  selected: stagingMapOptions.selectedGroups,
                  onSelect: _selectGroups,
                ),
                const Divider(thickness: 1),
              ],
            ),
          ),
          ListTile(
            title: Text(
              texts.optionsSheet.layersSection,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            subtitle: Column(
              mainAxisSize: MainAxisSize.min,
              children: GeoMapLayer.values
                  .map(
                    (e) => CheckboxListTile(
                      title: Text(e.label),
                      value: stagingMapOptions.layers.contains(e),
                      onChanged:
                          stagingMapOptions.layers.length == 1 &&
                              stagingMapOptions.layers.single == e
                          ? null
                          : (v) => _toggleLayer(e, isEnabled: v ?? false),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  void _apply() {
    AnalyticsService.I.track(MapsOptionsApply(stagingMapOptions));
    widget.apply(stagingMapOptions);
  }

  void _toggleLayer(GeoMapLayer layer, {required bool isEnabled}) {
    AnalyticsService.I.track(MapsLayerToggle(layer, isEnabled: isEnabled));
    setState(
      () => stagingMapOptions = stagingMapOptions.copyWith(
        layers: isEnabled
            ? stagingMapOptions.layers.union({layer})
            : stagingMapOptions.layers.difference({layer}),
      ),
    );
  }

  Future<void> _selectGroups() async {
    final texts = Translations.of(context).maps;
    final rslt = await _select<Group>(
      stream: ref.read(databaseServiceProvider).groups.streamAll(),
      selected: stagingMapOptions.selectedGroups.toList(),
      title: texts.pickerTitles.groups,
      entityType: AnalyticsEntityType.group,
    );

    if (rslt != null && mounted) {
      setState(() {
        stagingMapOptions = stagingMapOptions.copyWith(
          selectedGroups: rslt.toSet(),
        );
      });
    }
  }

  Future<void> _selectClasses() async {
    final texts = Translations.of(context).maps;
    final rslt = await _select<Class>(
      stream: ref.read(databaseServiceProvider).classes.streamAll(),
      selected: stagingMapOptions.selectedClasses.toList(),
      title: texts.pickerTitles.classes,
      entityType: AnalyticsEntityType.class$,
    );

    if (rslt != null && mounted) {
      setState(() {
        stagingMapOptions = stagingMapOptions.copyWith(
          selectedClasses: rslt.toSet(),
        );
      });
    }
  }

  Future<void> _selectServices() async {
    final texts = Translations.of(context).maps;
    final rslt = await _select<Service>(
      stream: ref.read(databaseServiceProvider).services.streamAll(),
      selected: stagingMapOptions.selectedServices.toList(),
      title: texts.pickerTitles.services,
      entityType: AnalyticsEntityType.service,
    );

    if (rslt != null && mounted) {
      setState(() {
        stagingMapOptions = stagingMapOptions.copyWith(
          selectedServices: rslt.toSet(),
        );
      });
    }
  }

  Future<void> _selectStores() async {
    final texts = Translations.of(context).maps;
    final rslt = await _select<Store>(
      stream: ref.read(databaseServiceProvider).stores.streamAll(),
      selected: stagingMapOptions.selectedStores.toList(),
      title: texts.pickerTitles.stores,
      entityType: AnalyticsEntityType.store,
    );

    if (rslt != null && mounted) {
      setState(() {
        stagingMapOptions = stagingMapOptions.copyWith(
          selectedStores: rslt.toSet(),
        );
      });
    }
  }

  Future<void> _selectFamilies() async {
    final texts = Translations.of(context).maps;
    final rslt = await _select<Family>(
      stream: ref.read(databaseServiceProvider).families.streamAll(),
      selected: stagingMapOptions.selectedFamilies.toList(),
      title: texts.pickerTitles.families,
      entityType: AnalyticsEntityType.family,
    );

    if (rslt != null && mounted) {
      setState(() {
        stagingMapOptions = stagingMapOptions.copyWith(
          selectedFamilies: rslt.toSet(),
        );
      });
    }
  }

  Future<void> _selectStreets() async {
    final texts = Translations.of(context).maps;
    final rslt = await _select<Street>(
      stream: ref.read(databaseServiceProvider).streets.streamAll(),
      selected: stagingMapOptions.selectedStreets.toList(),
      title: texts.pickerTitles.streets,
      entityType: AnalyticsEntityType.street,
    );

    if (rslt != null && mounted) {
      setState(() {
        stagingMapOptions = stagingMapOptions.copyWith(
          selectedStreets: rslt.toSet(),
        );
      });
    }
  }

  Future<void> _selectAreas() async {
    final texts = Translations.of(context).maps;
    final rslt = await _select<Area>(
      stream: ref.read(databaseServiceProvider).areas.streamAll(),
      selected: stagingMapOptions.selectedAreas.toList(),
      title: texts.pickerTitles.areas,
      entityType: AnalyticsEntityType.area,
    );

    if (rslt != null && mounted) {
      setState(() {
        stagingMapOptions = stagingMapOptions.copyWith(
          selectedAreas: rslt.toSet(),
        );
      });
    }
  }

  Future<List<T>?> _select<T extends ViewableWithID>({
    required PaginatableStreamBase<T> stream,
    required List<T> selected,
    required String title,
    required AnalyticsEntityType entityType,
  }) async {
    final texts = Translations.of(context).maps;
    final search = BehaviorSubject<String?>.seeded(null);

    final controller = ViewableObjectListController<T>(
      objectsPaginatableStream: stream,
      filterStream: search.map((s) => s ?? ''),
    );
    final selection = ListSelectionCubit.alwaysActive(selected);

    final rslt = await Navigator.of(context).push(
      MaterialPageRoute<bool>(
        builder: (context) => Scaffold(
          appBar: AppBar(
            title: TitleSearchField(
              searchStream: search,
              title: Text(title),
            ),
            actions: [
              StreamBuilder<List<T>>(
                initialData: controller.currentFilteredObjectsOrNull,
                stream: controller.filteredObjectsStream,
                builder: (_, shownItemsSnapshot) {
                  final shownItems = shownItemsSnapshot.data ?? const [];

                  return BlocBuilder<ListSelectionCubit, ListSelectionState>(
                    bloc: selection,
                    builder: (_, state) => SelectAllOrNoneButton(
                      areAllShownItemsSelected: state.areAllSelected(
                        shownItems,
                      ),
                      onSelectAll: () => selection.selectAll(shownItems),
                      onSelectNone: () => selection.deselectAll(shownItems),
                    ),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Symbols.done),
                onPressed: () => Navigator.of(context).pop(true),
                tooltip: texts.optionsSheet.done,
              ),
            ],
          ),
          body: ViewableObjectList(
            objectsController: controller,
            selection: selection,
          ),
        ),
      ),
    );

    if (rslt == true) {
      final confirmedSelection = selection.state.selectedOfType<T>().toList();
      await selection.close();
      AnalyticsService.I.track(
        MapsDataSelect(entityType, selectedCount: confirmedSelection.length),
      );
      unawaited(
        controller.dispose().then((_) async {
          if (search.isClosed) return;

          await search.close();
        }),
      );

      return confirmedSelection;
    }
    await selection.close();
    await controller.dispose().then((_) async {
      if (search.isClosed) return;

      await search.close();
    });

    return null;
  }
}
