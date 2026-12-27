import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/tappable_input_field.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/people/application/person_edit/person_memberships_form_controller.dart';
import 'package:church_admin/src/features/people/domain/person_edit/memberships_load_state.dart';
import 'package:church_admin/src/features/people/domain/person_edit/person_edit_error.dart';
import 'package:church_admin/src/features/people/domain/person_edit/person_memberships.dart';
import 'package:church_admin/src/features/people/domain/person_edit/person_rule_violation.dart';
import 'package:church_admin/src/features/people/domain/person_edit/person_rule_violation_section.dart';
import 'package:church_admin/src/features/people/presentation/widgets/person/memberships_summary.dart';
import 'package:church_admin/src/features/people/presentation/widgets/person/person_rule_violation_messages.dart';
import 'package:church_admin/src/features/people/presentation/widgets/person_service_selection_page.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

class PersonEditMembershipsSection extends StatelessWidget {
  final PersonMembershipsFormController form;
  final ValueListenable<Set<PersonRuleViolation>> violations;

  const PersonEditMembershipsSection({
    required this.form,
    required this.violations,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).people;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ValueListenableBuilder<MembershipsLoadState>(
          valueListenable: form.loadState,
          builder: (_, loadState, _) =>
              AdvancedFieldBuilder<PersonMemberships, PersonEditError>(
                field: form.memberships,
                builder: (context, state, _) {
                  final error = state.error;
                  final services = state.value.servicesWithTheirSelectedGroups;

                  return TappableInputField<PersonMemberships>(
                    key: PersonEditMembershipsSectionKeys.field,
                    value: state.value,
                    isEmpty: false,
                    focusNode: form.memberships.focusNode,
                    decoration: InputDecoration(
                      labelText: texts.personEditMembershipsSection.label,
                      errorMaxLines: 3,
                      errorText: switch ((error, loadState)) {
                        (final error?, _) => Translations.of(
                          context,
                        ).people.editError(error: error),
                        (_, MembershipsLoadFailed()) =>
                          texts.edit.membershipsLoadFailed,
                        _ => null,
                      },
                      prefixIcon: switch (loadState) {
                        MembershipsLoading() => const Center(
                          heightFactor: 1,
                          widthFactor: 1,
                          child: SizedBox.square(
                            dimension: 30,
                            child: CircularProgressIndicator(),
                          ),
                        ),
                        _ => null,
                      },
                    ),
                    onTap: state.readOnly ? null : () => _select(context),
                    child: MembershipsSummary(services: services),
                  );
                },
              ),
        ),
        PersonRuleViolationMessages(
          violations: violations,
          section: PersonRuleViolationSection.memberships,
        ),
      ],
    );
  }

  Future<void> _select(BuildContext context) async {
    final result = await Navigator.of(context).push<Set<Service>>(
      MaterialPageRoute(
        builder: (_) => PersonServiceSelectionPage(
          selected: form.servicesWithTheirSelectedGroups.toSet(),
        ),
      ),
    );

    if (result != null && !form.isDisposed) form.selectServices(result);
  }
}

abstract final class PersonEditMembershipsSectionKeys extends WidgetKeys {
  static const Key field = ValueKey((PersonEditMembershipsSectionKeys, #field));
}
