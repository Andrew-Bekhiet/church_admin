import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:material_ui/material_ui.dart';

class PersonIdentitySection extends StatelessWidget {
  final Person person;

  const PersonIdentitySection({required this.person, super.key});

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).people;

    return Column(
      children: [
        ListTile(
          title: Text(texts.personFields.gender),
          subtitle: Text(person.gender.label),
        ),
        ListTile(
          title: Text(texts.personFields.martialStatus),
          subtitle: Text(person.martialStatus?.label ?? ''),
        ),
        ListTile(
          title: Text(texts.personFields.personType),
          subtitle: Text(person.personType?.name ?? ''),
        ),
      ],
    );
  }
}
