import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/features/data_entry/domain/models/copied_entity_property.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/copiable_property_widget.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/person_affiliations_section.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/person_church_section.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/person_contact_section.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/person_history_section.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/person_identity_section.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/person_location_section.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/person_tags_section.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/person_work_and_study_section.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class PersonDetailsList extends StatelessWidget {
  final Person person;
  final VoidCallback onLoadAllServices;
  final VoidCallback onLoadAllClasses;
  final VoidCallback onLoadAllGroups;

  const PersonDetailsList({
    required this.person,
    required this.onLoadAllServices,
    required this.onLoadAllClasses,
    required this.onLoadAllGroups,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return SliverList(
      delegate: SliverChildListDelegate([
        PersonContactSection(person: person),
        const Divider(thickness: 1),
        PersonAffiliationsSection(
          person: person,
          onLoadAllServices: onLoadAllServices,
          onLoadAllClasses: onLoadAllClasses,
          onLoadAllGroups: onLoadAllGroups,
        ),
        const Divider(),
        PersonWorkAndStudySection(person: person),
        const Divider(thickness: 1),
        PersonIdentitySection(person: person),
        const Divider(thickness: 1),
        PersonChurchSection(person: person),
        const Divider(),
        PersonTagsSection(person: person),
        CopiablePropertyWidget(
          'ملاحظات',
          person.notes,
          onCopied: () => AnalyticsService.I.track(
            const EntityPropertyCopy(CopiedEntityProperty.notes),
          ),
          showErrorIfEmpty: false,
        ),
        const Divider(thickness: 1),
        PersonHistorySection(person: person),
        ListTile(
          title: FilledButton.icon(
            icon: const Icon(Symbols.query_stats),
            label: const Text('احصائيات'),
            onPressed: () => _analysis(context, person),
          ),
        ),
        const Divider(thickness: 1),
        PersonLocationSection(person: person),
        const SizedBox(height: 50),
      ]),
    );
  }

  Future<void> _analysis(BuildContext context, Person person) async {
    AnalyticsService.I.track(EntityStatisticsOpen(person));
    await PersonAnalysisRoute(
      person: person,
    ).push(context);
  }
}
