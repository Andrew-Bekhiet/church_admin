import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:church_admin/src/features/attendance_export/presentation/widgets/attendance_export_outcome_body.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class AttendanceExportCompletedView extends StatelessWidget {
  final AttendanceExportCompleted state;

  const AttendanceExportCompletedView({required this.state, super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AttendanceExportCubit>();
    final colorScheme = ColorScheme.of(context);
    final AttendanceExportCompleted(:file, :options) = state;
    final dateFormat = DateFormat.yMMMMd('ar-EG');
    final range = options.period.range;
    final period = range.isSingleDay
        ? dateFormat.format(range.start)
        : 'من ${dateFormat.format(range.start)} إلى ${dateFormat.format(range.end)}';

    return AttendanceExportOutcomeBody(
      icon: Symbols.check_circle,
      iconColor: colorScheme.primary,
      title: 'تم تصدير الحضور بنجاح',
      details: '${cubit.meeting.name}\n$period',
      actions: [
        FilledButton.icon(
          key: AttendanceExportCompletedViewKeys.open,
          onPressed: () => cubit.openFile(file),
          icon: const Icon(Symbols.open_in_new),
          label: const Text('فتح الملف'),
        ),
        OutlinedButton.icon(
          key: AttendanceExportCompletedViewKeys.share,
          style: OutlinedButton.styleFrom(
            foregroundColor: colorScheme.onSurface,
          ),
          onPressed: () => unawaited(cubit.shareFile(file)),
          icon: const Icon(Symbols.share),
          label: const Text('مشاركة الملف'),
        ),
        TextButton(
          key: AttendanceExportCompletedViewKeys.exportAnother,
          style: TextButton.styleFrom(foregroundColor: colorScheme.onSurface),
          onPressed: cubit.editOptions,
          child: const Text('تصدير ملف آخر'),
        ),
      ],
    );
  }
}

abstract final class AttendanceExportCompletedViewKeys extends WidgetKeys {
  static const Key open = ValueKey((AttendanceExportCompletedViewKeys, #open));
  static const Key share = ValueKey((
    AttendanceExportCompletedViewKeys,
    #share,
  ));
  static const Key exportAnother = ValueKey((
    AttendanceExportCompletedViewKeys,
    #exportAnother,
  ));
}
