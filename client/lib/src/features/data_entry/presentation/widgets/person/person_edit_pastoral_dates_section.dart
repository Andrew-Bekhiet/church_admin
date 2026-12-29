import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/data_entry/application/person_edit/person_pastoral_dates_form_controller.dart';
import 'package:church_admin/src/features/data_entry/domain/person_edit/person_edit_error.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_date_field.dart';
import 'package:material_ui/material_ui.dart';

class PersonEditPastoralDatesSection extends StatelessWidget {
  final PersonPastoralDatesFormController form;

  const PersonEditPastoralDatesSection({required this.form, super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(),
        AdvancedDateField<PersonEditError>(
          key: PersonEditPastoralDatesSectionKeys.lastKodas,
          field: form.lastKodas,
          label: 'أخر تناول',
          clearable: false,
          translateError: PersonEditError.messageOf,
        ),
        AdvancedDateField<PersonEditError>(
          field: form.lastConfession,
          label: 'أخر اعتراف',
          clearable: false,
          translateError: PersonEditError.messageOf,
        ),
        const Divider(),
        AdvancedDateField<PersonEditError>(
          key: PersonEditPastoralDatesSectionKeys.lastVisit,
          field: form.lastVisit,
          label: 'أخر افتقاد',
          clearable: false,
          withTime: true,
          translateError: PersonEditError.messageOf,
        ),
        AdvancedDateField<PersonEditError>(
          field: form.lastCall,
          label: 'أخر مكالمة',
          clearable: false,
          withTime: true,
          translateError: PersonEditError.messageOf,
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
