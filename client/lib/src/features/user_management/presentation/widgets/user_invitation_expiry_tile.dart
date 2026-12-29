import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:collection/collection.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class UserInvitationExpiryTile extends StatelessWidget {
  final DateTime expiresAt;
  final DateTime firstDate;
  final DateTime lastDate;
  final ValueChanged<DateTime> onExpiryChanged;

  bool get _canExtend => !lastDate.isBefore(firstDate);

  DateTime get _initialDate {
    if (expiresAt.isBefore(firstDate)) return firstDate;
    if (expiresAt.isAfter(lastDate)) return lastDate;

    return expiresAt;
  }

  const UserInvitationExpiryTile({
    required this.expiresAt,
    required this.firstDate,
    required this.lastDate,
    required this.onExpiryChanged,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).userManagement;

    return ListTile(
      title: Text(texts.invitationExpiry.title),
      subtitle: Text(DateFormat.yMd('ar-EG').add_jm().format(expiresAt)),
      trailing: IconButton(
        icon: const Icon(Symbols.edit_calendar),
        tooltip: texts.invitationExpiry.changeTooltip,
        onPressed: _canExtend ? () => _pickExpiry(context) : null,
      ),
      enabled: _canExtend,
      onTap: _canExtend ? () => _pickExpiry(context) : null,
    );
  }

  Future<void> _pickExpiry(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );

    if (picked == null) return;

    final endOfPickedDay = DateUtils.dateOnly(
      picked,
    ).add(const Duration(days: 1)).subtract(const Duration(minutes: 1));

    onExpiryChanged([endOfPickedDay, lastDate].min);
  }
}
