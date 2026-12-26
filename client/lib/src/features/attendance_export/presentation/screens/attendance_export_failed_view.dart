import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:church_admin/src/features/attendance_export/presentation/widgets/attendance_export_outcome_body.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class AttendanceExportFailedView extends StatelessWidget {
  final AttendanceExportFailure failure;

  const AttendanceExportFailedView({required this.failure, super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AttendanceExportCubit>();
    final colorScheme = ColorScheme.of(context);

    return AttendanceExportOutcomeBody(
      icon: Symbols.error,
      iconColor: colorScheme.error,
      title: 'تعذر تصدير الحضور',
      details: switch (failure) {
        AttendanceExportFailure.offline =>
          'تحقق من الاتصال بالإنترنت ثم حاول مرة أخرى.\nاختياراتك محفوظة.',
        AttendanceExportFailure.timedOut => 'استغرق تجهيز الملف وقتًا أطول من المسموح.\nاختر فترة أقصر ثم حاول مرة أخرى.',
        AttendanceExportFailure.permissionDenied =>
          'ليس لديك صلاحية تصدير حضور هذا الاجتماع.',
        AttendanceExportFailure.noAttendanceDays ||
        AttendanceExportFailure.noMatchingPeople ||
        AttendanceExportFailure.unknown =>
          'حدث خطأ أثناء تجهيز الملف. حاول مرة أخرى.',
      },
      actions: [
        if (failure != AttendanceExportFailure.permissionDenied)
          FilledButton.icon(
            key: AttendanceExportFailedViewKeys.retry,
            onPressed: () => unawaited(cubit.startExport()),
            icon: const Icon(Symbols.refresh),
            label: const Text('إعادة المحاولة'),
          ),
        OutlinedButton(
          key: AttendanceExportFailedViewKeys.editOptions,
          style: OutlinedButton.styleFrom(
            foregroundColor: colorScheme.onSurface,
          ),
          onPressed: cubit.editOptions,
          child: const Text('تعديل الاختيارات'),
        ),
      ],
    );
  }
}

abstract final class AttendanceExportFailedViewKeys extends WidgetKeys {
  static const Key retry = ValueKey((AttendanceExportFailedViewKeys, #retry));
  static const Key editOptions = ValueKey((
    AttendanceExportFailedViewKeys,
    #editOptions,
  ));
}
