import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/attendance_export/application/attendance_export_cubit.dart';
import 'package:church_admin/src/features/attendance_export/application/attendance_export_state.dart';
import 'package:church_admin/src/features/attendance_export/presentation/utils/date_time_range_in_words.dart';
import 'package:church_admin/src/features/data_export/presentation/widgets/export_outcome_body.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class AttendanceExportCompletedView extends StatelessWidget {
  final AttendanceExportCompleted state;

  const AttendanceExportCompletedView({required this.state, super.key});

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);
    final cubit = context.read<AttendanceExportCubit>();
    final colorScheme = ColorScheme.of(context);
    final AttendanceExportCompleted(:file, :options) = state;

    return ExportOutcomeBody(
      icon: Symbols.check_circle,
      iconColor: colorScheme.primary,
      title: texts.attendanceExport.completed.title,
      details:
          '${cubit.meeting.name}\n${options.period.range.inWordsOf(texts)}',
      actions: [
        FilledButton.icon(
          key: AttendanceExportCompletedViewKeys.open,
          onPressed: () => unawaited(_openFile(context)),
          icon: const Icon(Symbols.open_in_new),
          label: Text(texts.attendanceExport.completed.open),
        ),
        OutlinedButton.icon(
          key: AttendanceExportCompletedViewKeys.share,
          style: OutlinedButton.styleFrom(
            foregroundColor: colorScheme.onSurface,
          ),
          onPressed: () => unawaited(cubit.shareFile(file)),
          icon: const Icon(Symbols.share),
          label: Text(texts.attendanceExport.completed.share),
        ),
        TextButton(
          key: AttendanceExportCompletedViewKeys.exportAnother,
          style: TextButton.styleFrom(foregroundColor: colorScheme.onSurface),
          onPressed: cubit.editOptions,
          child: Text(texts.attendanceExport.completed.exportAnother),
        ),
      ],
    );
  }

  Future<void> _openFile(BuildContext context) async {
    final texts = Translations.of(context).attendanceExport.completed;
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final hasOpened = await context.read<AttendanceExportCubit>().tryOpenFile(
      state.file,
    );
    if (hasOpened || !context.mounted) return;

    scaffoldMessenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(content: Text(texts.notOpened)),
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
