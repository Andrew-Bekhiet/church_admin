import 'package:church_admin/src/core/services/database/dao_bases/streamable_dao.dart';
import 'package:church_admin/src/core/services/database_service.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/filter.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/primitive_operator.dart';
import 'package:church_admin/src/features/data_entry/domain/models/address.dart';
import 'package:church_admin/src/features/data_entry/domain/models/area.dart';
import 'package:church_admin/src/features/data_entry/domain/models/district.dart';
import 'package:church_admin/src/features/data_entry/domain/models/relationships/areas_streets.dart';
import 'package:church_admin/src/features/data_entry/domain/models/street.dart';
import 'package:church_admin/src/features/data_entry/domain/models/viewable_with_id.dart';
import 'package:church_admin/src/features/data_entry/presentation/viewable_object_list_controller.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/form_fields/object_selection_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

class AddressDistrictStreetAreaFields extends StatelessWidget {
  final Address address;
  final bool enabled;
  final bool required;
  final ViewableObjectListController<T> Function<T extends ViewableWithID>(
    StreamableDAO<T> dao,
    Stream<String?> searchStream, {
    List<Filter> where,
  })
  listControllerFor;
  final void Function(District?) onDistrictChanged;
  final void Function(Street?) onStreetChanged;
  final void Function(Area?) onAreaChanged;

  const AddressDistrictStreetAreaFields({
    required this.address,
    required this.enabled,
    required this.required,
    required this.listControllerFor,
    required this.onDistrictChanged,
    required this.onStreetChanged,
    required this.onAreaChanged,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KeyedSubtree(
          key: AddressDistrictStreetAreaFieldsKeys.district,
          child: ObjectSelectionField<District, District?>(
            key: ValueKey(address.district),
            enabled: enabled,
            onCreateCustom: (name) =>
                DatabaseService.I.metadata.districts.createObject(
                  newObject: District(id: const Uuid().v4(), name: name),
                ),
            listController: (s) =>
                listControllerFor(DatabaseService.I.metadata.districts, s),
            initialValue: address.district,
            dialogFieldLabel: 'الحي',
            builder: (_, state) => switch (state.value) {
              final selected? => Text(selected.name),
              null => null,
            },
            onChanged: onDistrictChanged,
          ),
        ),
        KeyedSubtree(
          key: AddressDistrictStreetAreaFieldsKeys.street,
          child: ObjectSelectionField<Street, Street?>(
            key: ValueKey(address.street),
            enabled: enabled,
            listController: (s) => listControllerFor(
              DatabaseService.I.streets,
              s,
              where: switch (address.area) {
                final area? => [
                  Filter(
                    StreetFields().areasRel.redirectTo(
                      AreasStreetsFields().areaId,
                    ),
                    PrimitiveOperator.eq,
                    area.id,
                  ),
                ],
                null => <Filter>[],
              },
            ),
            initialValue: address.street,
            dialogFieldLabel: 'الشارع الرئيسي',
            builder: (_, state) => switch (state.value) {
              final selected? => Text(selected.name),
              null => null,
            },
            onChanged: onStreetChanged,
            validator: (value) =>
                value == null && required ? 'يجب إدخال الشارع' : null,
          ),
        ),
        KeyedSubtree(
          key: AddressDistrictStreetAreaFieldsKeys.area,
          child: ObjectSelectionField<Area, Area?>(
            key: ValueKey(address.area),
            enabled: enabled,
            listController: (s) => listControllerFor(
              DatabaseService.I.areas,
              s,
              where: switch (address.street) {
                final street? => [
                  Filter(
                    AreaFields().streets.redirectTo(StreetFields().id),
                    PrimitiveOperator.eq,
                    street.id,
                  ),
                ],
                null => <Filter>[],
              },
            ),
            initialValue: address.area,
            dialogFieldLabel: 'المنطقة',
            builder: (_, state) => switch (state.value) {
              final selected? => Text(selected.name),
              null => null,
            },
            onChanged: onAreaChanged,
            validator: (value) =>
                value == null && required ? 'يجب إدخال المنطقة' : null,
          ),
        ),
      ],
    );
  }
}

abstract final class AddressDistrictStreetAreaFieldsKeys extends WidgetKeys {
  static const Key district = ValueKey((
    AddressDistrictStreetAreaFieldsKeys,
    #district,
  ));
  static const Key street = ValueKey((
    AddressDistrictStreetAreaFieldsKeys,
    #street,
  ));
  static const Key area = ValueKey((
    AddressDistrictStreetAreaFieldsKeys,
    #area,
  ));
}
