import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/show_more_list.dart';
import 'package:church_admin/src/features/meetings/domain/models/class.dart';
import 'package:church_admin/src/features/meetings/domain/models/group.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:material_ui/material_ui.dart';

class PersonAffiliationsSection extends StatelessWidget {
  final Person person;
  final VoidCallback onLoadAllServices;
  final VoidCallback onLoadAllClasses;
  final VoidCallback onLoadAllGroups;

  const PersonAffiliationsSection({
    required this.person,
    required this.onLoadAllServices,
    required this.onLoadAllClasses,
    required this.onLoadAllGroups,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).people;

    return Column(
      children: [
        ListTile(
          title: Text(texts.personAffiliationsSection.services),
          subtitle: ShowMoreList<Service>(
            items: person.services ?? [],
            onLoadAll: onLoadAllServices,
          ),
        ),
        ListTile(
          title: Text(texts.personAffiliationsSection.classes),
          subtitle: ShowMoreList<Class>(
            items: person.classes ?? [],
            onLoadAll: onLoadAllClasses,
          ),
        ),
        ListTile(
          title: Text(texts.personAffiliationsSection.groups),
          subtitle: ShowMoreList<Group>(
            items: person.groups ?? [],
            onLoadAll: onLoadAllGroups,
          ),
        ),
      ],
    );
  }
}
