import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/attendance_export/application/attendance_export_cubit.dart';
import 'package:church_admin/src/features/attendance_export/domain/models/attendance_export_failure.dart';
import 'package:church_admin/src/features/data_export/presentation/widgets/export_outcome_body.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class AttendanceExportFailedView extends StatelessWidget {
  final AttendanceExportFailure failure;

  const AttendanceExportFailedView({required this.failure, super.key});

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).attendanceExport.failed;
    final cubit = context.read<AttendanceExportCubit>();
    final colorScheme = ColorScheme.of(context);

    return ExportOutcomeBody(
      icon: Symbols.error,
      iconColor: colorScheme.error,
      title: texts.title,
      details: texts.details(failure: failure),
      actions: [
        if (failure != AttendanceExportFailure.permissionDenied)
          FilledButton.icon(
            key: AttendanceExportFailedViewKeys.retry,
            onPressed: () => unawaited(cubit.startExport()),
            icon: const Icon(Symbols.refresh),
            label: Text(texts.retry),
          ),
        OutlinedButton(
          key: AttendanceExportFailedViewKeys.editOptions,
          style: OutlinedButton.styleFrom(
            foregroundColor: colorScheme.onSurface,
          ),
          onPressed: cubit.editOptions,
          child: Text(texts.editOptions),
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
