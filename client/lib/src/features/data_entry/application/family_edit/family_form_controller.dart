import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/families_dao.dart';
import 'package:church_admin/src/features/contacts/application/phone_contacts_edit/phone_contacts_form_controller.dart';
import 'package:church_admin/src/features/data_entry/application/address/address_form_controller.dart';
import 'package:church_admin/src/features/data_entry/application/address/address_form_services.dart';
import 'package:church_admin/src/features/data_entry/application/object_edit/object_form_controller.dart';
import 'package:church_admin/src/features/data_entry/application/person_edit/person_form_values.dart';
import 'package:church_admin/src/features/data_entry/domain/family_edit/family_edit_intent.dart';
import 'package:church_admin/src/features/data_entry/domain/models/church.dart';
import 'package:church_admin/src/features/data_entry/domain/models/family.dart';
import 'package:church_admin/src/features/data_entry/domain/models/martial_status.dart';
import 'package:church_admin/src/features/data_entry/domain/object_edit/object_edit_error.dart';
import 'package:church_admin/src/features/data_entry/presentation/viewable_object_list_controller.dart';
import 'package:church_admin/src/features/data_entry/utils/searchable_dao_list_controller.dart';
import 'package:collection/collection.dart';
import 'package:uuid/uuid.dart' show Uuid;

class FamilyFormController extends ObjectFormController<Family> {
  Family? _savedFamily;
  final FamiliesDAO _familiesDAO;
  final AnalyticsService _analyticsService;
  final AddressFormServices _addressServices;

  late final address = AddressFormController(
    initialAddress: initialDraft.address,
    services: _addressServices,
    isRequired: () => true,
  );
  late final relatives = AdvancedFormController(debugName: 'relatives');
  late final phones = FamilyPhoneContactsFormController(
    saved: initialDraft.contacts,
    analyticsService: _analyticsService,
  );
  late final church = AdvancedFieldController<Church?, ObjectEditError>(
    initialValue: initialDraft.church,
  );
  late final status = AdvancedFieldController<MartialStatus?, ObjectEditError>(
    initialValue: initialDraft.status,
  );
  late final deceasedSpouseName = AdvancedTextFieldController<ObjectEditError>(
    initialValue: initialDraft.deceasedSpouseName ?? '',
  );
  late final marriageDate = AdvancedFieldController<DateTime?, ObjectEditError>(
    initialValue: initialDraft.marriageDate,
  );
  late final notes = AdvancedTextFieldController<ObjectEditError>(
    initialValue: initialDraft.notes ?? '',
  );
  late final parents = AdvancedFieldController<Set<Family>, ObjectEditError>(
    initialValue: initialDraft.parents?.toSet() ?? const {},
    validator: (parents) => _includesThisFamily(parents)
        ? ObjectEditError.familyIsItsOwnParent
        : null,
  );
  late final children = AdvancedFieldController<Set<Family>, ObjectEditError>(
    initialValue: initialDraft.children?.toSet() ?? const {},
    validator: (children) => _includesThisFamily(children)
        ? ObjectEditError.familyIsItsOwnChild
        : null,
  );
  late final lastVisit = AdvancedFieldController<DateTime?, ObjectEditError>(
    initialValue: initialDraft.lastVisit?.time,
  );
  late final lastFatherVisit =
      AdvancedFieldController<DateTime?, ObjectEditError>(
        initialValue: initialDraft.lastFatherVisit?.time,
      );

  bool get isWidowed => switch (status.fieldValue) {
    MartialStatus.widowed || MartialStatus.widowedWithoutChildren => true,
    _ => false,
  };

  Family get _relativesBaseline => savedObject ?? initialDraft;

  @override
  Family? get savedObject => _savedFamily;

  FamilyFormController({
    required FamilyEditIntent intent,
    required this._familiesDAO,
    required this._analyticsService,
    required this._addressServices,
    required super.currentUserId,
  }) : _savedFamily = switch (intent) {
         UpdateFamily(:final family) => family,
         CreateFamily() => null,
       },
       super(
         initialDraft: switch (intent) {
           UpdateFamily(:final family) => family,
           final CreateFamily create => create.draftFamily(const Uuid().v4()),
         },
         debugName: 'family',
       ) {
    registerFields([
      photo,
      name,
      church,
      status,
      deceasedSpouseName,
      marriageDate,
      notes,
      color,
      lastVisit,
      lastFatherVisit,
    ]);
    relatives.registerFields([parents, children]);
    addSubform(address);
    addSubform(phones);
    addSubform(relatives);
  }

  ViewableObjectListController<Family> familiesMatching(
    Stream<String?> search,
  ) => SearchableDaoListController.over(_familiesDAO, search);

  void useLoadedRelatives(Family loaded) {
    final saved = savedObject;
    if (saved == null || isDisposed) return;

    final parentsUntouched = _hasRelatives(parents, saved.parents);
    final childrenUntouched = _hasRelatives(children, saved.children);
    final withRelatives = saved.copyWith(
      parents: loaded.parents ?? saved.parents,
      children: loaded.children ?? saved.children,
    );
    _savedFamily = withRelatives;

    _showLoadedRelatives(
      parents,
      shown: saved.parents,
      loaded: withRelatives.parents,
      untouched: parentsUntouched,
    );
    _showLoadedRelatives(
      children,
      shown: saved.children,
      loaded: withRelatives.children,
      untouched: childrenUntouched,
    );
    if (parentsUntouched && childrenUntouched) {
      relatives.registerFields([parents, children]);
    }
  }

  @override
  Family toObject() => initialDraft.copyWith(
    name: PersonFormValues.text(initialDraft.name, name.fieldValue),
    address: address.toAddress(),
    contacts: phones.familyContacts,
    church: church.fieldValue,
    status: status.fieldValue ?? initialDraft.status,
    deceasedSpouseName: switch (deceasedSpouseName.fieldValue.trim()) {
      '' => null,
      final name => name,
    },
    marriageDate: marriageDate.fieldValue,
    notes: PersonFormValues.optionalText(
      initialDraft.notes,
      notes.fieldValue,
    ),
    color: color.fieldValue,
    parents: PersonFormValues.listOf(
      _relativesBaseline.parents,
      parents.fieldValue,
    ),
    children: PersonFormValues.listOf(
      _relativesBaseline.children,
      children.fieldValue,
    ),
    lastVisit: recordedByMeIfDateChanged(lastVisit, initialDraft.lastVisit),
    lastFatherVisit: recordedByMeIfDateChanged(
      lastFatherVisit,
      initialDraft.lastFatherVisit,
      isFatherVisit: true,
    ),
  );

  void _showLoadedRelatives(
    AdvancedFieldController<Set<Family>, ObjectEditError> field, {
    required List<Family>? shown,
    required List<Family>? loaded,
    required bool untouched,
  }) {
    if (untouched) {
      field.prefill({...?loaded});

      return;
    }

    final notShownYet = {...?loaded}.difference({...?shown});
    if (notShownYet.isNotEmpty) {
      field.prefill({...field.fieldValue, ...notShownYet});
    }
  }

  bool _hasRelatives(
    AdvancedFieldController<Set<Family>, ObjectEditError> field,
    List<Family>? relatives,
  ) => const SetEquality<Family>().equals(
    field.fieldValue,
    relatives?.toSet() ?? const {},
  );

  bool _includesThisFamily(Set<Family> families) =>
      families.any((family) => family.id == initialDraft.id);
}
