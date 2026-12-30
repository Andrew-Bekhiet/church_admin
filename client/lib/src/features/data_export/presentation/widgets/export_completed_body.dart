import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/data_export/presentation/widgets/export_outcome_body.dart';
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
    final texts = Translations.of(context).dataExport.completed;

    return ExportOutcomeBody(
      icon: Symbols.check_circle,
      iconColor: ColorScheme.of(context).primary,
      title: texts.title,
      actions: [
        FilledButton.icon(
          key: ExportCompletedBodyKeys.open,
          onPressed: onDownload,
          icon: const Icon(Symbols.open_in_new),
          label: Text(texts.openFileButton),
        ),
        OutlinedButton(
          key: ExportCompletedBodyKeys.dismiss,
          onPressed: onDismiss,
          child: Text(texts.backToSavedFilesButton),
        ),
      ],
    );
  }
}

abstract final class ExportCompletedBodyKeys extends WidgetKeys {
  static const Key open = ValueKey((ExportCompletedBodyKeys, #open));
  static const Key dismiss = ValueKey((ExportCompletedBodyKeys, #dismiss));
}
