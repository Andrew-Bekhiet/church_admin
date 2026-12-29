import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class PersonChurchSection extends StatelessWidget {
  final Person person;

  const PersonChurchSection({required this.person, super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          title: const Text('الكنيسة'),
          subtitle: Text(person.church?.name ?? ''),
        ),
        ListTile(
          title: const Text('أب الاعتراف'),
          subtitle: Text(person.father?.name ?? ''),
        ),
        ListTile(
          title: const Text('خادم؟'),
          subtitle: Text(person.isServant ? 'نعم' : 'لا'),
          trailing: switch (person.user) {
            final user? when person.isServant && user.email != null =>
              IconButton(
                key: PersonChurchSectionKeys.linkedUserButton,
                onPressed: () =>
                    ViewUserRoute(uid: user.uid, user: user).push(context),
                icon: const Icon(Symbols.manage_accounts),
                tooltip: 'عرض بيانات الخادم',
              ),
            _ => null,
          },
        ),
        if (person.isServant)
          ListTile(
            title: const Text('الكنيسة التي يخدم بها'),
            subtitle: Text(person.servingChurch?.name ?? ''),
          ),
        if (person.isServant)
          ListTile(
            title: const Text('نوع الخدمة'),
            subtitle: Text(person.serviceType ?? ''),
          ),
        if (person.gender.canBeShammas)
          ListTile(
            title: const Text('شماس؟'),
            subtitle: Text(person.isShammas ? 'نعم' : 'لا'),
          ),
        if (person.gender.canBeShammas && person.isShammas)
          ListTile(
            title: const Text('رتبة الشموسية'),
            subtitle: Text(person.shammasLevel?.name ?? ''),
          ),
        ListTile(
          title: const Text('الحالة الروحية'),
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
