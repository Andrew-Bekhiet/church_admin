import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/church_admin.dart';
import 'package:uuid/uuid.dart' show Uuid;

class StoreFormController extends ObjectFormController<Store> {
  @override
  final Store? savedObject;

  final FamiliesDAO _familiesDAO;
  final AddressFormServices _addressServices;

  late final address = AddressFormController(
    initialAddress: initialDraft.address,
    services: _addressServices,
    isRequired: () => true,
  );
  late final family = AdvancedFieldController<Family?, ObjectEditError>(
    initialValue: initialDraft.family,
    validator: (family) =>
        family == null && address.geolocation.fieldValue == null
        ? ObjectEditError.familyOrLocationRequired
        : null,
  );

  StoreFormController({
    required StoreEditIntent intent,
    required this._familiesDAO,
    required this._addressServices,
    required super.currentUserId,
  }) : savedObject = switch (intent) {
         UpdateStore(:final store) => store,
         CreateStore() => null,
       },
       super(
         initialDraft: switch (intent) {
           UpdateStore(:final store) => store,
           final CreateStore create => create.draftStore(const Uuid().v4()),
         },
         debugName: 'store',
       ) {
    registerFields([photo, name, family, color]);
    addSubform(address);
    family.subscribeToFields([address.geolocation]);
  }

  ViewableObjectListController<Family> familiesMatching(
    Stream<String?> search,
  ) => SearchableDaoListController.over(_familiesDAO, search);

  @override
  Store toObject() => initialDraft.copyWith(
    name: PersonFormValues.text(initialDraft.name, name.fieldValue),
    address: address.toAddress(),
    family: family.fieldValue,
    familyId: family.fieldValue?.id,
    color: color.fieldValue,
  );
}
