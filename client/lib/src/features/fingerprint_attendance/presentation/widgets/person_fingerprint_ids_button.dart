import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/fingerprint_attendance/presentation/widgets/person_fingerprint_ids_sheet.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class PersonFingerprintIdsButton extends ConsumerWidget {
  final Person person;

  const PersonFingerprintIdsButton({required this.person, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return IconButton(
      key: PersonFingerprintIdsButtonKeys.self,
      tooltip: Translations.of(context).fingerprintAttendance.idsButton.tooltip,
      onPressed: () => unawaited(
        PersonFingerprintIdsSheet.show(
          context,
          fingerprintIds: ref.read(databaseServiceProvider).fingerprintIds,
          person: person,
        ),
      ),
      icon: const Icon(Symbols.fingerprint),
    );
  }
}

abstract final class PersonFingerprintIdsButtonKeys extends WidgetKeys {
  static const Key self = ValueKey((PersonFingerprintIdsButtonKeys, #self));
}
