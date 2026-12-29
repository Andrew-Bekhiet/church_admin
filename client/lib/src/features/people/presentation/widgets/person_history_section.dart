import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/features/entity_kit/application/viewable_object_list_controller.dart';
import 'package:church_admin/src/features/history/domain/models/history_kind.dart';
import 'package:church_admin/src/features/history/domain/models/history_tracking.dart';
import 'package:church_admin/src/features/history/presentation/widgets/history_property.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class PersonHistorySection extends ConsumerWidget {
  final Person person;

  const PersonHistorySection({required this.person, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Translations.of(context).people;
    final databaseService = ref.read(databaseServiceProvider);

    return Column(
      children: [
        HistoryProperty(
          name: texts.personFields.lastKodas,
          trackedAs: TrackedHistory(HistoryKind.kodas, person),
          value: person.lastKodas?.time,
          showTime: false,
          getHistoryListController: () => ViewableObjectListController(
            objectsPaginatableStream: databaseService.history
                .paginatePersonKodasHistory(
                  personId: person.id,
                ),
          ),
          onRecordNow: () => databaseService.history.recordKodas(
            personId: person.id,
            day: DateTime.now(),
          ),
        ),
        HistoryProperty(
          name: texts.personFields.lastConfession,
          trackedAs: TrackedHistory(HistoryKind.confession, person),
          value: person.lastConfession?.time,
          showTime: false,
          getHistoryListController: () => ViewableObjectListController(
            objectsPaginatableStream: databaseService.history
                .paginatePersonConfessionHistory(personId: person.id),
          ),
          onRecordNow: () => databaseService.history.updatePersonLastConfession(
            personId: person.id,
            lastConfession: DateTime.now(),
          ),
        ),
        const Divider(thickness: 1),
        HistoryProperty(
          name: texts.personFields.lastVisit,
          trackedAs: TrackedHistory(HistoryKind.visit, person),
          value: person.lastVisit?.time,
          getHistoryListController: () => ViewableObjectListController(
            objectsPaginatableStream: databaseService.history
                .paginatePersonVisitHistory(
                  personId: person.id,
                ),
          ),
          onRecordNow: () => databaseService.history.updatePersonLastVisit(
            personId: person.id,
            lastVisit: DateTime.now(),
          ),
        ),
        HistoryProperty(
          name: texts.fields.lastCall,
          trackedAs: TrackedHistory(HistoryKind.call, person),
          value: person.lastCall?.time,
          getHistoryListController: () => ViewableObjectListController(
            objectsPaginatableStream: databaseService.history
                .paginatePersonCallHistory(
                  personId: person.id,
                ),
          ),
          onRecordNow: () => databaseService.history.updatePersonLastCall(
            personId: person.id,
            lastCall: DateTime.now(),
          ),
        ),
        HistoryProperty(
          name: texts.fields.lastDataUpdate,
          trackedAs: TrackedHistory(HistoryKind.edit, person),
          value: person.lastEdit?.time,
          getHistoryListController: () => ViewableObjectListController(
            objectsPaginatableStream: databaseService.history
                .paginateEditHistory<Person>(
                  id: person.id,
                ),
          ),
        ),
      ],
    );
  }
}
