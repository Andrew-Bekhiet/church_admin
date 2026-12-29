import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class ExportCompletedBody extends StatelessWidget {
  final VoidCallback onDownload;
  final VoidCallback onDismiss;

  const ExportCompletedBody({
    required this.onDownload,
    required this.onDismiss,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).dataExport;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            Icon(
              Symbols.check_circle,
              size: 80,
              color: colorScheme.primary,
            ),
            Text(
              texts.completed.title,
              style: theme.textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: onDownload,
              icon: const Icon(Symbols.open_in_new),
              label: Text(texts.completed.openFileButton),
            ),
            OutlinedButton(
              onPressed: onDismiss,
              child: Text(texts.completed.backToSavedFilesButton),
            ),
          ],
        ),
      ),
    );
  }
}
