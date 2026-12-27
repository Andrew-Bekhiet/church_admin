import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_card.dart';
import 'package:material_ui/material_ui.dart';

class PersonLocationSection extends StatelessWidget {
  final Person person;

  const PersonLocationSection({required this.person, super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          title: const Text('المنطقة'),
          subtitle: switch (person.address?.area) {
            final area? => ViewableObjectCard(area),
            null => null,
          },
        ),
        ListTile(
          title: const Text('الشارع'),
          subtitle: switch (person.address?.street) {
            final street? => ViewableObjectCard(street),
            null => null,
          },
        ),
        if (person.family case final family?)
          ListTile(
            title: const Text('العائلة'),
            subtitle: Align(
              alignment: AlignmentDirectional.centerStart,
              child: ViewableObjectCard(family),
            ),
          ),
      ],
    );
  }
}
