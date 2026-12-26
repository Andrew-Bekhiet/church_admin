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
    return ExportOutcomeBody(
      icon: Symbols.check_circle,
      iconColor: ColorScheme.of(context).primary,
      title: 'تم تصدير البيانات بنجاح',
      actions: [
        FilledButton.icon(
          onPressed: onDownload,
          icon: const Icon(Symbols.open_in_new),
          label: const Text('فتح الملف'),
        ),
        OutlinedButton(
          onPressed: onDismiss,
          child: const Text('العودة لقائمة الملفات المحفوظة'),
        ),
      ],
    );
  }
}
