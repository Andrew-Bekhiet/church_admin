import 'dart:async';

import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/widgets/search_field.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/application/viewable_object_list_controller.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/image_object_widget.dart';
import 'package:church_admin/src/features/meetings/domain/models/group.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/services_hierarchy_list.dart';
import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rxdart/rxdart.dart';

class PersonServiceSelectionPage extends ConsumerStatefulWidget {
  final Set<Service> selected;

  const PersonServiceSelectionPage({required this.selected, super.key});

  @override
  ConsumerState<PersonServiceSelectionPage> createState() =>
      _PersonServiceSelectionPageState();
}

class _PersonServiceSelectionPageState
    extends ConsumerState<PersonServiceSelectionPage>
    with TickerProviderStateMixin {
  final search = BehaviorSubject<String?>.seeded(null);
  late final listController = ViewableObjectListController<Service>(
    objectsPaginatableStream: ref
        .read(databaseServiceProvider)
        .services
        .streamAll(
          searchQuery: search,
        ),
  );

  late final BehaviorSubject<Map<String, Service>> selected =
      BehaviorSubject.seeded({for (final s in widget.selected) s.id: s});

  final _animationControllers = <Object, AnimationController>{};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: SearchField(searchSink: search, autofocus: false),
        actions: [
          IconButton(
            key: PersonServiceSelectionPageKeys.confirmButton,
            onPressed: () =>
                Navigator.of(context).pop(selected.value.values.toSet()),
            icon: const Icon(Symbols.check),
          ),
        ],
      ),
      body: ServicesHierarchyList(
        listController: listController,
        showClasses: false,
        groupBuilder:
            (
              _, {
              required service,
              required group,
            }) => StreamBuilder<bool>(
              initialData: _isGroupSelected(selected.value, service, group),
              stream: selected.map(
                (selection) => _isGroupSelected(selection, service, group),
              ),
              builder: (_, entryChecked) => CheckboxListTile(
                onChanged: (c) {
                  if (c ?? false) {
                    selected.add({
                      ...selected.value,
                      service.id: (selected.value[service.id] ?? service)
                          .copyWith(
                            groups: [
                              ...selected.value[service.id]?.groups ?? [],
                              group,
                            ],
                          ),
                    });
                  } else {
                    final selectedService = selected.value[service.id];
                    if (selectedService == null) return;

                    selected.add({
                      ...selected.value,
                      service.id: selectedService.copyWith(
                        groups: selectedService.groups
                            ?.where((o) => o.id != group.id)
                            .toList(),
                      ),
                    });
                  }
                },
                value: entryChecked.requireData,
                secondary: ImageObjectWidget(group),
                title: Text(group.name),
              ),
            ),
        serviceTrailingBuilder:
            (
              _,
              s, {
              onLongPress,
              onTap,
              subtitle,
              trailing,
            }) => StreamBuilder<bool>(
              initialData: selected.value.containsKey(s.id),
              stream: selected.map(
                (selection) => selection.containsKey(s.id),
              ),
              builder: (_, entryChecked) => Checkbox(
                key: PersonServiceSelectionPageKeys.checkboxFor(s.id),
                onChanged: (c) {
                  if (c ?? false) {
                    selected.add({
                      ...selected.value,
                      s.id: s.copyWith(groups: []),
                    });
                  } else {
                    selected.add({...selected.value..remove(s.id)});
                  }
                },
                value: entryChecked.requireData,
              ),
            ),
      ),
    );
  }

  bool _isGroupSelected(
    Map<String, Service> selection,
    Service service,
    Group group,
  ) {
    final selectedGroups = selection[service.id]?.groups;
    final selectedGroup = selectedGroups?.singleWhereOrNull(
      (g) => g.id == group.id,
    );

    return selectedGroup != null;
  }

  @override
  void dispose() {
    for (final c in _animationControllers.values) {
      c.dispose();
    }

    unawaited(listController.dispose());
    unawaited(search.close());
    unawaited(selected.close());
    super.dispose();
  }
}

abstract final class PersonServiceSelectionPageKeys extends WidgetKeys {
  static const Key confirmButton = ValueKey((
    PersonServiceSelectionPageKeys,
    #confirmButton,
  ));

  static Key checkboxFor(String serviceId) =>
      ValueKey((PersonServiceSelectionPageKeys, #checkboxFor, serviceId));
}
