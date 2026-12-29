import 'package:church_admin/church_admin.dart';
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
