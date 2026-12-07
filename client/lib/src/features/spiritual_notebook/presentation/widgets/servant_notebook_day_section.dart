import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// The marks of one day and the communion and confession buttons.
class ServantNotebookDaySection extends StatelessWidget {
  final DayView dayView;
  final void Function(String itemKey, int value) onMarkItem;
  final VoidCallback onRecordCommunion;
  final VoidCallback onRecordConfession;

  const ServantNotebookDaySection({
    required this.dayView,
    required this.onMarkItem,
    required this.onRecordCommunion,
    required this.onRecordConfession,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'علامات يوم ${dayView.day}',
          style: TextTheme.of(
            context,
          ).titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        ServantNotebookDayCard(dayView: dayView, onMarkItem: onMarkItem),
        const SizedBox(height: 12),
        Row(
          spacing: 10,
          children: [
            Expanded(
              child: OutlinedButton.icon(
                key: ServantNotebookScreenKeys.communionButton,
                onPressed: onRecordCommunion,
                icon: const Icon(Symbols.church),
                label: const Text('اتناولت النهارده'),
              ),
            ),
            Expanded(
              child: OutlinedButton.icon(
                key: ServantNotebookScreenKeys.confessionButton,
                onPressed: onRecordConfession,
                icon: const Icon(Symbols.favorite),
                label: const Text('اعترفت النهارده'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
