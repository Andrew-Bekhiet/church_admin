import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/persons_dao.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/presentation/screens/view_object_details.dart';
import 'package:church_admin/src/features/fingerprint_attendance/presentation/widgets/person_fingerprint_ids_button.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/people/domain/person_edit/person_edit_intent.dart';
import 'package:church_admin/src/features/people/presentation/widgets/person_details_list.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_user_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rxdart/rxdart.dart';

class ViewPerson extends ConsumerStatefulWidget {
  final Person? person;
  final String personId;

  const ViewPerson({required this.personId, this.person, super.key});

  @override
  ConsumerState<ViewPerson> createState() => _ViewPersonState();
}

class _ViewPersonState extends ConsumerState<ViewPerson> {
  static const int _collapsedListLimit = 4;

  final scrollController = ScrollController();

  final _servicesLimit = BehaviorSubject<int?>.seeded(_collapsedListLimit);
  final _classesLimit = BehaviorSubject<int?>.seeded(_collapsedListLimit);
  final _groupsLimit = BehaviorSubject<int?>.seeded(_collapsedListLimit);

  late final stream = _personWithLimitedListsFrom(
    ref.read(databaseServiceProvider).persons,
  );

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).people;

    return ViewObjectDetails<Person>(
      objectId: widget.personId,
      object: widget.person,
      objectStream: stream,
      detailsBuilder: (_, person) => PersonDetailsList(
        person: person,
        onLoadAllServices: () => _servicesLimit.add(null),
        onLoadAllClasses: () => _classesLimit.add(null),
        onLoadAllGroups: () => _groupsLimit.add(null),
      ),
      editButtonBuilder: (context, person) => IconButton(
        key: ViewPersonKeys.editButton,
        tooltip: texts.viewPerson.editTooltip,
        onPressed: () => EditPersonRoute(
          intent: UpdatePerson(person: person),
        ).push(context),
        icon: const Icon(Symbols.edit),
      ),
      appBarActionsBuilder: (_, person, baseActions) => [
        // A build without CORE_API_BASE_URL has no notebook to open, and
        // while follow-up is off nothing of the notebook is read here.
        if (ref.read(coreApiConfigProvider).isConfigured &&
            ref
                .read(featureFlagsRepoProvider)
                .enableSpiritualNotebookSupervision)
          BlocBuilder<
            SpiritualNotebookBootstrapCubit,
            SpiritualNotebookBootstrapState
          >(
            bloc: ref.read(spiritualNotebookBootstrapCubitProvider),
            builder: (context, bootstrap) {
              final notebookPerson = ResolvedPersonInfo.fromPerson(person);
              if (!_followsInNotebook(notebookPerson, bootstrap)) {
                return const SizedBox.shrink();
              }

              return IconButton(
                key: ViewPersonKeys.spiritualNotebookButton,
                tooltip: texts.view.notebook,
                onPressed: () => unawaited(
                  ServantMemberLookupRoute(
                    person: notebookPerson,
                  ).push(context),
                ),
                icon: const Icon(Symbols.auto_stories),
              );
            },
          ),
        if (ref
                .read(authBlocProvider)
                .currentUserData
                ?.canManageFingerprintIdsOf(person) ??
            false)
          PersonFingerprintIdsButton(person: person),
        ...baseActions,
      ],
      notFoundBuilder: (context) => Center(
        child: Text(
          texts.viewPerson.notFound,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
    );
  }

  // Whether the user follows [person] in the spiritual notebook: by the Core's
  // cohort list once it is loaded, before that by his Church Admin grants.
  bool _followsInNotebook(
    ResolvedPersonInfo person,
    SpiritualNotebookBootstrapState bootstrap,
  ) => switch (bootstrap) {
    SpiritualNotebookBootstrapLoaded(:final cohorts) =>
      person.cohortIn(cohorts) != null,
    _ => person.mayBeFollowedBy(
      CoreUserRole.of(ref.read(authBlocProvider).currentUserData),
    ),
  };

  Stream<Person?> _personWithLimitedListsFrom(PersonsDAO persons) =>
      Rx.combineLatest3(
        _servicesLimit.distinct(),
        _classesLimit.distinct(),
        _groupsLimit.distinct(),
        (a, b, c) => (a, b, c),
      ).switchMap(
        (limits) => persons.streamSingleById(
          id: widget.personId,
          servicesLimit: limits.$1,
          classesLimit: limits.$2,
          groupsLimit: limits.$3,
        ),
      );

  @override
  void dispose() {
    scrollController.dispose();

    unawaited(_servicesLimit.close());
    unawaited(_classesLimit.close());
    unawaited(_groupsLimit.close());

    super.dispose();
  }
}

abstract final class ViewPersonKeys extends WidgetKeys {
  static const Key editButton = ValueKey((ViewPersonKeys, #editButton));
  static const Key spiritualNotebookButton = ValueKey(
    (ViewPersonKeys, #spiritualNotebookButton),
  );
}
