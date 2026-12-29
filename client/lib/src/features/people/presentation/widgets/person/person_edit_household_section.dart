import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_single_object_selection_field.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/object_selection_preview.dart';
import 'package:church_admin/src/features/families/domain/models/family.dart';
import 'package:church_admin/src/features/maps/data/models/spatial.dart';
import 'package:church_admin/src/features/people/application/person_edit/person_household_form_controller.dart';
import 'package:church_admin/src/features/people/domain/person_edit/person_edit_error.dart';
import 'package:church_admin/src/features/people/domain/person_edit/person_rule_violation.dart';
import 'package:church_admin/src/features/people/domain/person_edit/person_rule_violation_section.dart';
import 'package:church_admin/src/features/people/presentation/widgets/person/person_rule_violation_messages.dart';
import 'package:church_admin/src/features/places/presentation/widgets/address/address_form_section.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

class PersonEditHouseholdSection extends StatelessWidget {
  final PersonHouseholdFormController form;
  final ValueListenable<Set<PersonRuleViolation>> violations;
  final Future<Point?> Function(BuildContext) onChooseLocationOnMap;

  const PersonEditHouseholdSection({
    required this.form,
    required this.violations,
    required this.onChooseLocationOnMap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).people;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListenableBuilder(
          listenable: form.family,
          builder: (_, _) => switch (form.showsAddress) {
            true => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AddressFormSection(
                  form: form.address,
                  label: texts.personEditHouseholdSection.addressAndLocation,
                  onChooseLocationOnMap: onChooseLocationOnMap,
                ),
                PersonRuleViolationMessages(
                  violations: violations,
                  section: PersonRuleViolationSection.household,
                ),
              ],
            ),
            false => const SizedBox.shrink(),
          },
        ),
        AdvancedSingleObjectSelectionField<Family, PersonEditError>(
          key: PersonEditHouseholdSectionKeys.familyField,
          field: form.family,
          label: texts.personFields.family,
          translateError: (error) =>
              Translations.of(context).people.editError(error: error),
          listController: form.familyListController,
          errorMaxLines: 2,
          clearable: form.isCreate,
          previewBuilder: ObjectSelectionPreview.new,
        ),
      ],
    );
  }
}

abstract final class PersonEditHouseholdSectionKeys extends WidgetKeys {
  static const Key familyField = ValueKey((
    PersonEditHouseholdSectionKeys,
    #familyField,
  ));
}
