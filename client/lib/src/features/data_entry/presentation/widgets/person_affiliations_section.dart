import 'package:church_admin/src/features/data_entry/domain/models/class.dart';
import 'package:church_admin/src/features/data_entry/domain/models/group.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/data_entry/domain/models/service.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/show_more_list.dart';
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
    return Column(
      children: [
        ListTile(
          title: const Text('الخدمات التي يوجد بها'),
          subtitle: ShowMoreList<Service>(
            items: person.services ?? [],
            onLoadAll: onLoadAllServices,
          ),
        ),
        ListTile(
          title: const Text('الفصول التي يوجد بها'),
          subtitle: ShowMoreList<Class>(
            items: person.classes ?? [],
            onLoadAll: onLoadAllClasses,
          ),
        ),
        ListTile(
          title: const Text('المجموعات التي يشارك بها'),
          subtitle: ShowMoreList<Group>(
            items: person.groups ?? [],
            onLoadAll: onLoadAllGroups,
          ),
        ),
      ],
    );
  }
}
