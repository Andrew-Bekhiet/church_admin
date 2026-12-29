import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/families_dao.dart';
import 'package:church_admin/src/features/contacts/domain/models/family_phone_contact.dart';
import 'package:church_admin/src/features/data_entry/application/address/address_form_controller.dart';
import 'package:church_admin/src/features/data_entry/application/address/address_form_services.dart';
import 'package:church_admin/src/features/data_entry/application/person_edit/person_form_section.dart';
import 'package:church_admin/src/features/data_entry/domain/models/address.dart';
import 'package:church_admin/src/features/data_entry/domain/models/family.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person_derived_data.dart';
import 'package:church_admin/src/features/data_entry/domain/person_edit/person_edit_error.dart';
import 'package:church_admin/src/features/entity_kit/presentation/viewable_object_list_controller.dart';

class PersonHouseholdFormController extends AdvancedFormController
    implements PersonFormSection {
  final Person _startingPerson;
  final bool isCreate;
  final FamiliesDAO _families;
  final AddressFormServices _addressServices;
  final AnalyticsService _analyticsService;

  Address? _addressCarriedByPerson;
  Family? _familyBeforeLatestChange;

  late final family = AdvancedFieldController<Family?, PersonEditError>(
    initialValue: _startingPerson.family,
    validator: (family) => family == null && hasNoAddress
        ? (isCreate
              ? PersonEditError.familyOrAddressRequired
              : PersonEditError.familyRequired)
        : null,
  );
  late final address = AddressFormController(
    initialAddress: _startingPerson.family?.address ?? _startingPerson.address,
    services: _addressServices,
    isRequired: () => family.fieldValue == null,
  );

  bool get showsAddress => isCreate || family.fieldValue != null;

  bool get canEditFamilyAddress => switch (family.fieldValue) {
    null => isCreate,
    Family(:final id) => !isCreate && id == _startingPerson.family?.id,
  };

  bool get canHaveFamilyNumbers =>
      family.fieldValue != null || (isCreate && editedAddress != null);

  List<FamilyPhoneContact> get savedFamilyContacts =>
      !isCreate && family.fieldValue?.id == _startingPerson.family?.id
      ? _startingPerson.visibleFamilyContacts
      : const [];

  Address? get editedAddress => address.wasEditedSinceBaseline
      ? address.toAddress()
      : _addressCarriedByPerson;

  bool get hasNoAddress => switch (editedAddress) {
    null || const Address() => true,
    _ => false,
  };

  PersonHouseholdFormController({
    required Person startingPerson,
    required this.isCreate,
    required this._families,
    required this._addressServices,
  }) : _startingPerson = startingPerson,
       _analyticsService = _addressServices.analytics,
       _addressCarriedByPerson = startingPerson.address,
       _familyBeforeLatestChange = startingPerson.family,
       super(debugName: 'household') {
    registerFields([family]);
    addSubform(address);
    addRelation(family, (family) => family, _followFamily);
    _updateAddressEditability();
  }

  @override
  Person editedVersionOf(Person person) => person.copyWith(
    family: family.fieldValue,
    familyId: family.fieldValue?.id,
    address: editedAddress,
  );

  ViewableObjectListController<Family> familyListController(
    Stream<String?> search,
  ) => ViewableObjectListController(
    objectsPaginatableStream: _families.streamAllWithAddresses(
      searchQuery: search,
    ),
  );

  void _followFamily(Family? chosen) {
    final backToStartingFamily = chosen?.id == _startingPerson.family?.id;

    _addressCarriedByPerson = switch ((backToStartingFamily, chosen)) {
      (true, _) => _startingPerson.address,
      (false, Family(:final address)) => address,
      (false, null) =>
        _familyBeforeLatestChange?.address ?? _addressCarriedByPerson,
    };
    _familyBeforeLatestChange = chosen;

    final shownAddressBeforeChange = address.toAddress();
    address.loadAsNewBaseline(chosen?.address ?? _addressCarriedByPerson);
    _updateAddressEditability();
    _maybeTrackPersonAddressFromFamilyFill(chosen, shownAddressBeforeChange);
  }

  void _maybeTrackPersonAddressFromFamilyFill(
    Family? chosen,
    Address shownAddressBeforeChange,
  ) {
    final chosenAddress = chosen?.address;
    if (chosen == null ||
        chosenAddress == null ||
        chosenAddress == shownAddressBeforeChange) {
      return;
    }

    _analyticsService.track(PersonAddressFromFamilyFill(chosen));
  }

  void _updateAddressEditability() =>
      canEditFamilyAddress ? address.unmarkReadOnly() : address.markReadOnly();
}
