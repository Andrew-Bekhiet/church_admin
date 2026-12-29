import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/filter.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/primitive_operator.dart';
import 'package:church_admin/src/features/entity_kit/application/viewable_object_list_controller.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/gender_field.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/object_selection_field.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/object_selection_preview.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/user_management/application/user_form_cubit.dart';
import 'package:church_admin/src/features/user_management/domain/person_link.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class UserPersonLinkField extends ConsumerWidget {
  final PersonLink person;
  final bool allowCreatingNewPerson;
  final UserFormCubit cubit;

  const UserPersonLinkField({
    required this.person,
    required this.allowCreatingNewPerson,
    required this.cubit,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Translations.of(context).userManagement;
    final databaseService = ref.read(databaseServiceProvider);

    final isCreatingNewPerson = person is CreateNewPerson;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (allowCreatingNewPerson)
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: 8),
            child: SegmentedButton<bool>(
              segments: [
                ButtonSegment(
                  value: false,
                  label: Text(
                    texts.personLinkField.linkExisting,
                    key: UserPersonLinkFieldKeys.linkExistingPersonSegment,
                  ),
                ),
                ButtonSegment(
                  value: true,
                  label: Text(
                    texts.personLinkField.createNew,
                    key: UserPersonLinkFieldKeys.createNewPersonSegment,
                  ),
                ),
              ],
              selected: {isCreatingNewPerson},
              onSelectionChanged: (selection) => _switchMode(selection.first),
            ),
          ),
        if (person case CreateNewPerson(:final name, :final gender))
          GenderField(
            initialValue: gender,
            onChanged: (value) => cubit.selectPerson(
              CreateNewPerson(name: name, gender: value),
            ),
          )
        else
          ObjectSelectionField<Person, Person?>(
            key: UserPersonLinkFieldKeys.personField,
            initialValue: switch (person) {
              LinkExistingPerson(:final person) => person,
              NoPersonSelected() || CreateNewPerson() => null,
            },
            nullable: false,
            dialogFieldLabel: texts.personLinkField.person,
            listController: (search) => ViewableObjectListController(
              objectsPaginatableStream: databaseService.persons.streamAll(
                searchQuery: search,
                where: Stream.value([
                  Filter(PersonFields().uid, PrimitiveOperator.isNull, true),
                ]),
              ),
            ),
            onChanged: (selected) {
              if (selected == null) return;

              cubit.selectPerson(LinkExistingPerson(selected));
            },
            builder: (_, state) => switch (state.value) {
              final person? => ObjectSelectionPreview(person),
              null => null,
            },
          ),
      ],
    );
  }

  void _switchMode(bool createNew) {
    final target = createNew
        ? const CreateNewPerson(name: '', gender: Gender.male)
        : const NoPersonSelected();

    AnalyticsService.I.track(PersonLinkModeSwitch(target));
    cubit.selectPerson(target);
  }
}

abstract final class UserPersonLinkFieldKeys extends WidgetKeys {
  static const Key linkExistingPersonSegment = ValueKey((
    UserPersonLinkFieldKeys,
    #linkExistingPersonSegment,
  ));
  static const Key createNewPersonSegment = ValueKey((
    UserPersonLinkFieldKeys,
    #createNewPersonSegment,
  ));
  static const Key personField = ValueKey((
    UserPersonLinkFieldKeys,
    #personField,
  ));
}
