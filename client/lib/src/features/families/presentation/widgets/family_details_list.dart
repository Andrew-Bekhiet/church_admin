import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/features/contacts/presentation/widgets/phone_book_card.dart';
import 'package:church_admin/src/features/entity_kit/application/viewable_object_list_controller.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/copied_entity_property.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/copiable_property_widget.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_card.dart';
import 'package:church_admin/src/features/families/domain/models/family.dart';
import 'package:church_admin/src/features/history/domain/models/history_kind.dart';
import 'package:church_admin/src/features/history/domain/models/history_tracking.dart';
import 'package:church_admin/src/features/history/presentation/widgets/history_property.dart';
import 'package:church_admin/src/features/maps/domain/models/geomap_options.dart';
import 'package:church_admin/src/features/maps/presentation/widgets/view_geodata_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class FamilyDetailsList extends ConsumerWidget {
  final Family family;

  const FamilyDetailsList({required this.family, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Translations.of(context).families;
    final launcherService = ref.read(launcherServiceProvider);
    final phoneNumberService = ref.read(phoneNumberServiceProvider);
    final databaseService = ref.read(databaseServiceProvider);

    return SliverList(
      delegate: SliverChildListDelegate([
        PhoneBookCard(
          owner: family,
          family: family.contacts,
          onCall: (n, {required isFamilyNumber}) {
            AnalyticsService.I.track(
              ContactDialerOpen(family, isFamilyNumber: isFamilyNumber),
            );
            unawaited(
              launcherService.launchCall(
                phoneNumberService.formatInternational(n),
              ),
            );
          },
        ),
        CopiablePropertyWidget(
          texts.location.title,
          family.address?.toString(),
          onCopied: () => AnalyticsService.I.track(
            const EntityPropertyCopy(CopiedEntityProperty.address),
          ),
          additionalOptions: [
            if (family.geolocation != null)
              IconButton(
                icon: const Icon(Symbols.map),
                onPressed: () {
                  AnalyticsService.I.track(EntityMapShow(family));
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ViewGeodataMap(
                        initialGeomapOptions: GeomapOptions(
                          selectedFamilies: {family},
                        ),
                      ),
                    ),
                  );
                },
                tooltip: texts.location.showOnMap,
              ),
          ],
        ),
        ListTile(
          title: Text(texts.familyFields.church),
          subtitle: Text(family.church?.name ?? ''),
        ),
        ListTile(
          title: Text(texts.familyFields.status),
          subtitle: Text(family.status.label),
        ),
        if (family.marriageDate case final marriageDate?)
          ListTile(
            title: Text(texts.familyFields.marriageDate),
            subtitle: Text(DateFormat('yyyy/M/d').format(marriageDate)),
          ),
        if (family.deceasedSpouseName case final deceasedSpouseName?)
          ListTile(
            title: Text(texts.formFields.deceasedSpouseName),
            subtitle: Text(deceasedSpouseName),
          ),
        CopiablePropertyWidget(
          texts.familyFields.notes,
          family.notes,
          onCopied: () => AnalyticsService.I.track(
            const EntityPropertyCopy(CopiedEntityProperty.notes),
          ),
          showErrorIfEmpty: false,
        ),
        ListTile(
          title: Text(texts.details.area),
          subtitle: switch (family.address?.area) {
            final area? => ViewableObjectCard(area),
            null => null,
          },
        ),
        ListTile(
          title: Text(texts.details.street),
          subtitle: switch (family.address?.street) {
            final street? => ViewableObjectCard(street),
            null => null,
          },
        ),
        HistoryProperty(
          name: texts.familyFields.lastVisit,
          trackedAs: TrackedHistory(HistoryKind.visit, family),
          value: family.lastVisit?.time,
          getHistoryListController: () => ViewableObjectListController(
            objectsPaginatableStream: databaseService.history
                .paginateFamilyVisitHistory(
                  familyId: family.id,
                ),
          ),
          onRecordNow: () => databaseService.history.updateFamilyLastVisit(
            familyId: family.id,
            lastVisit: DateTime.now(),
          ),
        ),
        HistoryProperty(
          name: texts.formFields.lastFatherVisit,
          trackedAs: TrackedHistory(HistoryKind.fatherVisit, family),
          value: family.lastFatherVisit?.time,
          getHistoryListController: () => ViewableObjectListController(
            objectsPaginatableStream: databaseService.history
                .paginateFamilyVisitHistory(
                  familyId: family.id,
                  fatherVisit: true,
                ),
          ),
          onRecordNow: () => databaseService.history.updateFamilyLastVisit(
            familyId: family.id,
            lastVisit: DateTime.now(),
            isFatherVisit: true,
          ),
        ),
        HistoryProperty(
          name: texts.details.lastDataUpdate,
          trackedAs: TrackedHistory(HistoryKind.edit, family),
          value: family.lastEdit?.time,
          getHistoryListController: () => ViewableObjectListController(
            objectsPaginatableStream: databaseService.history
                .paginateEditHistory<Family>(
                  id: family.id,
                ),
          ),
        ),
      ]),
    );
  }
}
