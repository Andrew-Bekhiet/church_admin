import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class UserPersonLinkField extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final isCreatingNewPerson = person is CreateNewPerson;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (allowCreatingNewPerson)
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: 8),
            child: SegmentedButton<bool>(
              segments: const [
                ButtonSegment(
                  value: false,
                  label: Text(
                    'ربط بمخدوم موجود',
                    key: UserPersonLinkFieldKeys.linkExistingPersonSegment,
                  ),
                ),
                ButtonSegment(
                  value: true,
                  label: Text(
                    'إنشاء مخدوم جديد',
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
            dialogFieldLabel: 'المخدوم',
            listController: (search) => ViewableObjectListController(
              objectsPaginatableStream: DatabaseService.I.persons.streamAll(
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
            builder: (context, state) => switch (state.value) {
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
