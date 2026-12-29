import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/order_by.dart';
import 'package:church_admin/src/features/entity_kit/application/viewable_object_list_controller.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_list.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/core_status_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_cohort_people_filter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// «المخدومين»: Church Admin's own list of the people of [cohort]'s class,
/// service or group, each opening his page (data, attendance, visits). It
/// reads nothing from the Core.
class ServantCohortPeopleView extends ConsumerStatefulWidget {
  final CoreCohort cohort;

  const ServantCohortPeopleView({required this.cohort, super.key});

  @override
  ConsumerState<ServantCohortPeopleView> createState() =>
      _ServantCohortPeopleViewState();
}

class _ServantCohortPeopleViewState
    extends ConsumerState<ServantCohortPeopleView> {
  static String get _addedLater => t.notebookClass.people.addedLater;

  late final ViewableObjectListController<Person>? _people =
      switch (widget.cohort.churchAdminPeopleFilter) {
        final filter? => ViewableObjectListController(
          objectsPaginatableStream: ref
              .read(databaseServiceProvider)
              .persons
              .streamAll(
                where: Stream.value([filter]),
                orderBy: Stream.value([
                  OrderBy(field: PersonFields().studyYear),
                  OrderBy(field: PersonFields().name),
                ]),
              ),
        ),
        null => null,
      };

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).notebookClass;
    final people = _people;
    if (people == null) {
      final (title, subtitle) = switch (widget.cohort.kind) {
        CoreCohortKind.servants => (
          texts.people.empty.servants,
          texts.people.followedServants,
        ),
        CoreCohortKind.classCohort => (
          texts.people.empty.classCohort,
          _addedLater,
        ),
        CoreCohortKind.service => (
          texts.people.empty.service,
          _addedLater,
        ),
        CoreCohortKind.group => (
          texts.people.empty.group,
          _addedLater,
        ),
      };

      return CoreStatusView(
        key: ServantCohortPeopleViewKeys.noPeople,
        icon: Symbols.groups,
        title: title,
        subtitle: subtitle,
      );
    }

    return ViewableObjectList<Person>(
      key: ServantCohortPeopleViewKeys.people,
      objectsController: people,
    );
  }

  @override
  void dispose() {
    if (_people case final people?) unawaited(people.dispose());

    super.dispose();
  }
}

abstract final class ServantCohortPeopleViewKeys extends WidgetKeys {
  static const Key people = ValueKey((ServantCohortPeopleViewKeys, #people));
  static const Key noPeople = ValueKey(
    (ServantCohortPeopleViewKeys, #noPeople),
  );
}
