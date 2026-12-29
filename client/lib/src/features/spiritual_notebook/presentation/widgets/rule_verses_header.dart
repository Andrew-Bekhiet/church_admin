import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class RuleVersesHeader extends StatelessWidget {
  final VoidCallback onClose;

  const RuleVersesHeader({required this.onClose, super.key});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          AddRuleItemChoice.verses.label,
          style: TextTheme.of(context).titleLarge,
        ),
      ),
      IconButton(
        key: RuleVersesSheetKeys.close,
        tooltip: 'إغلاق',
        icon: const Icon(Symbols.close),
        onPressed: onClose,
      ),
    ],
  );
}
