import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class ArchivedMeetingNotice extends StatelessWidget {
  static const double _minHeight = 40;

  final Widget? restoreButton;

  const ArchivedMeetingNotice({this.restoreButton, super.key});

  @override
  Widget build(BuildContext context) {
    return Card.outlined(
      margin: EdgeInsets.zero,
      color: ColorScheme.of(context).surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: _minHeight),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 8,
                children: [
                  const Icon(Symbols.inventory_2),
                  Flexible(
                    child: Text(
                      Translations.of(context).meetings.archivedNotice,
                      style: TextTheme.of(context).titleMedium,
                    ),
                  ),
                ],
              ),
            ),
            ?restoreButton,
          ],
        ),
      ),
    );
  }
}
