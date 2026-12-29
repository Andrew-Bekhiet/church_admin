import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class PersonChurchSection extends StatelessWidget {
  final Person person;

  const PersonChurchSection({required this.person, super.key});

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).people;

    return Column(
      children: [
        ListTile(
          title: Text(texts.personFields.church),
          subtitle: Text(person.church?.name ?? ''),
        ),
        ListTile(
          title: Text(texts.fields.confessionFather),
          subtitle: Text(person.father?.name ?? ''),
        ),
        ListTile(
          title: Text(texts.personFields.isServant),
          subtitle: Text(
            person.isServant ? texts.answers.yes : texts.answers.no,
          ),
          trailing: switch (person.user) {
            final user? when person.isServant && user.email != null =>
              IconButton(
                key: PersonChurchSectionKeys.linkedUserButton,
                onPressed: () =>
                    ViewUserRoute(uid: user.uid, user: user).push(context),
                icon: const Icon(Symbols.manage_accounts),
                tooltip: texts.personServantTiles.linkedUserTooltip,
              ),
            _ => null,
          },
        ),
        if (person.isServant)
          ListTile(
            title: Text(texts.personFields.servingChurch),
            subtitle: Text(person.servingChurch?.name ?? ''),
          ),
        if (person.isServant)
          ListTile(
            title: Text(texts.personFields.serviceType),
            subtitle: Text(person.serviceType ?? ''),
          ),
        if (person.gender.canBeShammas)
          ListTile(
            title: Text(texts.personFields.isShammas),
            subtitle: Text(
              person.isShammas ? texts.answers.yes : texts.answers.no,
            ),
          ),
        if (person.gender.canBeShammas && person.isShammas)
          ListTile(
            title: Text(texts.personFields.shammasLevel),
            subtitle: Text(person.shammasLevel?.name ?? ''),
          ),
        ListTile(
          title: Text(texts.personFields.state),
          subtitle: Text(person.state?.name ?? ''),
          trailing: switch (person.state?.color) {
            final stateColor? => ClipRRect(
              borderRadius: const BorderRadius.all(
                Radius.circular(10),
              ),
              child: Container(
                width: 50,
                height: 50,
                color: stateColor,
              ),
            ),
            null => null,
          },
        ),
      ],
    );
  }
}

abstract final class PersonChurchSectionKeys extends WidgetKeys {
  static const Key linkedUserButton = ValueKey((
    PersonChurchSectionKeys,
    #linkedUserButton,
  ));
}
