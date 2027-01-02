import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/people/domain/models/person_derived_data.dart';
import 'package:church_admin/src/features/people/domain/models/work_status.dart';
import 'package:material_ui/material_ui.dart';

class PersonWorkAndStudySection extends StatelessWidget {
  final Person person;

  const PersonWorkAndStudySection({required this.person, super.key});

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).people;

    return Column(
      children: [
        ListTile(
          title: Text(texts.personFields.workStatus),
          subtitle: Text(person.workStatus?.label ?? ''),
        ),
        if (person.isStudent) ...[
          ListTile(
            title: Text(texts.personFields.studyYear),
            subtitle: Text(person.studyYear?.name ?? ''),
          ),
          if (person.isUniversityStudent)
            ListTile(
              title: Text(texts.personFields.college),
              subtitle: Text(person.college?.name ?? ''),
            )
          else
            ListTile(
              key: PersonWorkAndStudySectionKeys.school,
              title: Text(texts.personFields.school),
              subtitle: Text(person.school?.name ?? ''),
            ),
        ] else
          ListTile(
            title: Text(texts.personFields.qualification),
            subtitle: Text(person.qualification?.name ?? ''),
          ),
        if (person.canHaveDiscipline)
          ListTile(
            key: PersonWorkAndStudySectionKeys.discipline,
            title: Text(texts.personFields.discipline),
            subtitle: Text(person.discipline?.name ?? ''),
          ),
        if (person.workStatus == WorkStatus.employed ||
            person.workStatus == WorkStatus.retired) ...[
          ListTile(
            title: Text(texts.personFields.job),
            subtitle: Text(person.job?.name ?? ''),
          ),
          ListTile(
            title: Text(texts.personFields.jobDescription),
            subtitle: Text(person.jobDescription ?? ''),
          ),
        ],
      ],
    );
  }
}

abstract final class PersonWorkAndStudySectionKeys extends WidgetKeys {
  static const Key school = ValueKey((PersonWorkAndStudySectionKeys, #school));
  static const Key discipline = ValueKey(
    (PersonWorkAndStudySectionKeys, #discipline),
  );
}
