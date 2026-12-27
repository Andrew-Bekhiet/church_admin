import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_card.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:material_ui/material_ui.dart';

class PersonLocationSection extends StatelessWidget {
  final Person person;

  const PersonLocationSection({required this.person, super.key});

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).people;

    return Column(
      children: [
        ListTile(
          title: Text(texts.view.area),
          subtitle: switch (person.address?.area) {
            final area? => ViewableObjectCard(area),
            null => null,
          },
        ),
        ListTile(
          title: Text(texts.view.street),
          subtitle: switch (person.address?.street) {
            final street? => ViewableObjectCard(street),
            null => null,
          },
        ),
        if (person.family case final family?)
          ListTile(
            title: Text(texts.personFields.family),
            subtitle: Align(
              alignment: AlignmentDirectional.centerStart,
              child: ViewableObjectCard(family),
            ),
          ),
      ],
    );
  }
}
