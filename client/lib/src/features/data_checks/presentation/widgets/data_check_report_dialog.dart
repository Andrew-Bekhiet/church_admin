import 'dart:convert';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/data_checks_dao.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/data_checks/application/data_check_override_cubit.dart';
import 'package:church_admin/src/features/data_checks/application/data_check_override_state.dart';
import 'package:church_admin/src/features/data_checks/domain/models/data_check.dart';
import 'package:church_admin/src/features/data_checks/presentation/widgets/data_check_detail_row.dart';
import 'package:church_admin/src/features/data_checks/presentation/widgets/data_check_override_selector.dart';
import 'package:church_admin/src/features/data_checks/presentation/widgets/data_check_report_header.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class DataCheckReportDialog extends StatelessWidget {
  static Future<void> show(
    BuildContext context, {
    required DataChecksDAO dataChecks,
    required DataCheck dataCheck,
    required bool canChangeDataCheck,
  }) {
    AnalyticsService.I.track(DataCheckReportOpen(dataCheck));

    return showDialog<void>(
      context: context,
      builder: (_) => BlocProvider(
        create: (_) => DataCheckOverrideCubit(
          dataCheck: dataCheck,
          dao: dataChecks,
          analyticsService: AnalyticsService.I,
          loggingService: LoggingService.I,
        ),
        child: DataCheckReportDialog(canChangeDataCheck: canChangeDataCheck),
      ),
    );
  }

  final bool canChangeDataCheck;

  const DataCheckReportDialog({required this.canChangeDataCheck, super.key});

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).dataChecks;
    final textTheme = TextTheme.of(context);

    return BlocBuilder<DataCheckOverrideCubit, DataCheckOverrideState>(
      builder: (context, state) {
        final dataCheck = state.dataCheck;

        return PopScope(
          canPop: !state.isSaving,
          child: AlertDialog(
            key: DataCheckReportDialogKeys.dialog,
            title: Text(texts.reportDialog.title),
            scrollable: true,
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 16,
              children: [
                DataCheckReportHeader(dataCheck: dataCheck),
                for (final MapEntry(:key, :value)
                    in dataCheck.groupedChecks.entries)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 8,
                    children: [
                      Text(
                        texts.group(context: key),
                        style: textTheme.titleSmall,
                      ),
                      for (final detail in value)
                        DataCheckDetailRow(detail: detail),
                    ],
                  ),
                if (canChangeDataCheck) ...[
                  const Divider(),
                  const DataCheckOverrideSelector(),
                ],
                if (kDebugMode)
                  ExpansionTile(
                    title: Text(texts.reportDialog.fullDetails),
                    children: [
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: SelectableText(
                          const JsonEncoder.withIndent(
                            '  ',
                          ).convert(
                            dataCheck.checksDetails
                                .map((i) => i.toJson())
                                .toList(),
                          ),
                          style: textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: state.isSaving
                    ? null
                    : () => Navigator.of(context).pop(),
                child: Text(texts.reportDialog.close),
              ),
            ],
          ),
        );
      },
    );
  }
}

abstract final class DataCheckReportDialogKeys extends WidgetKeys {
  static const Key dialog = ValueKey((DataCheckReportDialogKeys, #dialog));
}
