import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/fingerprint_attendance/domain/models/person_fingerprint_id.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class PersonFingerprintIdTile extends StatelessWidget {
  final PersonFingerprintId fingerprintId;
  final VoidCallback? onRemove;

  const PersonFingerprintIdTile({
    required this.fingerprintId,
    required this.onRemove,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).fingerprintAttendance;
    final colorScheme = ColorScheme.of(context);
    final addedOn = DateFormat.yMd('ar-EG').format(fingerprintId.addedAt);

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: colorScheme.secondaryContainer,
        foregroundColor: colorScheme.onSecondaryContainer,
        child: const Icon(Symbols.fingerprint),
      ),
      title: Text(
        fingerprintId.employeeCode,
        key: PersonFingerprintIdTileKeys.employeeCodeFor(fingerprintId.id),
        style: TextTheme.of(context).titleMedium,
      ),
      subtitle: Text(
        texts.idTile.addedBy(
          name: fingerprintId.addedBy.name,
          addedOn: addedOn,
        ),
        key: PersonFingerprintIdTileKeys.addedByAndDateFor(fingerprintId.id),
      ),
      trailing: IconButton(
        key: PersonFingerprintIdTileKeys.removeButtonFor(fingerprintId.id),
        tooltip: texts.idTile.removeTooltip,
        color: colorScheme.error,
        onPressed: onRemove,
        icon: const Icon(Symbols.delete),
      ),
    );
  }
}

abstract final class PersonFingerprintIdTileKeys extends WidgetKeys {
  static Key employeeCodeFor(String fingerprintId) =>
      ValueKey((PersonFingerprintIdTileKeys, #employeeCodeFor, fingerprintId));
  static Key addedByAndDateFor(String fingerprintId) => ValueKey(
    (PersonFingerprintIdTileKeys, #addedByAndDateFor, fingerprintId),
  );
  static Key removeButtonFor(String fingerprintId) =>
      ValueKey((PersonFingerprintIdTileKeys, #removeButtonFor, fingerprintId));
}
