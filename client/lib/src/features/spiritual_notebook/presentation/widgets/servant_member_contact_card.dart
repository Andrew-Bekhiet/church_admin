import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/left_to_right_text.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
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
    final texts = Translations.of(context).notebookClass;

    return Card.outlined(
      color: ColorScheme.of(context).surfaceContainerLowest,
      child: Column(
        children: [
          ListTile(
            title: Text(texts.contact.lastCommunion),
            trailing: Text(
              lastCommunion?.leftToRightDate ?? texts.contact.notRecorded,
              key: ServantMemberContactCardKeys.lastCommunion,
            ),
          ),
          const Divider(height: 1),
          ListTile(
            title: Text(texts.contact.lastConfession),
            trailing: Text(
              lastConfession?.leftToRightDate ?? texts.contact.notRecorded,
              key: ServantMemberContactCardKeys.lastConfession,
            ),
          ),
          if (birthDate case final date?) ...[
            const Divider(height: 1),
            ListTile(
              title: Text(texts.contact.birthDate),
              trailing: Text(
                date.leftToRightDate,
                key: ServantMemberContactCardKeys.birthDate,
              ),
            ),
          ],
          if (phone case final number?) ...[
            const Divider(height: 1),
            ListTile(
              title: Text(texts.contact.phone),
              subtitle: Text(
                number.leftToRightWithArabicDigits,
                key: ServantMemberContactCardKeys.phone,
              ),
              trailing: IconButton.filledTonal(
                key: ServantMemberContactCardKeys.callButton,
                tooltip: texts.contact.call,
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
  static const Key lastCommunion = ValueKey(
    (ServantMemberContactCardKeys, #lastCommunion),
  );
  static const Key lastConfession = ValueKey(
    (ServantMemberContactCardKeys, #lastConfession),
  );
  static const Key birthDate = ValueKey(
    (ServantMemberContactCardKeys, #birthDate),
  );
  static const Key phone = ValueKey((ServantMemberContactCardKeys, #phone));
  static const Key callButton = ValueKey(
    (ServantMemberContactCardKeys, #callButton),
  );
}
