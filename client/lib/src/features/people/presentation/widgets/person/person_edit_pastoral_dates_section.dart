import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_date_field.dart';
import 'package:church_admin/src/features/people/application/person_edit/person_pastoral_dates_form_controller.dart';
import 'package:church_admin/src/features/people/domain/person_edit/person_edit_error.dart';
import 'package:material_ui/material_ui.dart';

class PersonEditPastoralDatesSection extends StatelessWidget {
  final PersonPastoralDatesFormController form;

  const PersonEditPastoralDatesSection({required this.form, super.key});

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).people;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(),
        AdvancedDateField<PersonEditError>(
          key: PersonEditPastoralDatesSectionKeys.lastKodas,
          field: form.lastKodas,
          label: texts.personFields.lastKodas,
          clearable: false,
          translateError: (error) =>
              Translations.of(context).people.editError(error: error),
        ),
        AdvancedDateField<PersonEditError>(
          field: form.lastConfession,
          label: texts.personFields.lastConfession,
          clearable: false,
          translateError: (error) =>
              Translations.of(context).people.editError(error: error),
        ),
        const Divider(),
        AdvancedDateField<PersonEditError>(
          key: PersonEditPastoralDatesSectionKeys.lastVisit,
          field: form.lastVisit,
          label: texts.personFields.lastVisit,
          clearable: false,
          withTime: true,
          translateError: (error) =>
              Translations.of(context).people.editError(error: error),
        ),
        AdvancedDateField<PersonEditError>(
          field: form.lastCall,
          label: texts.fields.lastCall,
          clearable: false,
          withTime: true,
          translateError: (error) =>
              Translations.of(context).people.editError(error: error),
        ),
      ],
    );
  }
}

abstract final class PersonEditPastoralDatesSectionKeys extends WidgetKeys {
  static const Key lastKodas = ValueKey((
    PersonEditPastoralDatesSectionKeys,
    #lastKodas,
  ));
  static const Key lastVisit = ValueKey((
    PersonEditPastoralDatesSectionKeys,
    #lastVisit,
  ));
}
