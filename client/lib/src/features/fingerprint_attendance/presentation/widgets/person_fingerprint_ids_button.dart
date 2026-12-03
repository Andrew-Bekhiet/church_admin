import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class PersonFingerprintIdsButton extends StatelessWidget {
  final Person person;

  const PersonFingerprintIdsButton({required this.person, super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      key: PersonFingerprintIdsButtonKeys.self,
      tooltip: 'بصمة الحضور',
      onPressed: () =>
          unawaited(PersonFingerprintIdsSheet.show(context, person: person)),
      icon: const Icon(Symbols.fingerprint),
    );
  }
}

abstract final class PersonFingerprintIdsButtonKeys extends WidgetKeys {
  static const Key self = ValueKey((PersonFingerprintIdsButtonKeys, #self));
}
