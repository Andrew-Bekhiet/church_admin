import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class ServantMemberContactCard extends StatelessWidget {
  final String? lastCommunion;
  final String? lastConfession;
  final String? birthDate;
  final String? phone;
  final ValueChanged<String> onCall;

  const ServantMemberContactCard({
    required this.onCall,
    this.lastCommunion,
    this.lastConfession,
    this.birthDate,
    this.phone,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Card.outlined(
      child: Column(
        children: [
          ListTile(
            title: const Text('آخر تناول'),
            trailing: Text(lastCommunion ?? 'غير مسجل'),
          ),
          const Divider(height: 1),
          ListTile(
            title: const Text('آخر اعتراف'),
            trailing: Text(lastConfession ?? 'غير مسجل'),
          ),
          if (birthDate case final date?) ...[
            const Divider(height: 1),
            ListTile(
              title: const Text('تاريخ الميلاد'),
              trailing: Text(date),
            ),
          ],
          if (phone case final number?) ...[
            const Divider(height: 1),
            ListTile(
              title: const Text('التليفون'),
              subtitle: Text(number),
              trailing: IconButton.filledTonal(
                key: ServantMemberContactCardKeys.callButton,
                tooltip: 'اتصال',
                icon: const Icon(Symbols.call),
                onPressed: () => onCall(number),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

abstract final class ServantMemberContactCardKeys extends WidgetKeys {
  static const Key callButton = ValueKey(
    (ServantMemberContactCardKeys, #callButton),
  );
}
