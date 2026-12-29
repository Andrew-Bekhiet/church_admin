import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/data_checks/domain/models/data_check.dart';
import 'package:church_admin/src/features/data_checks/domain/models/data_check_override.dart';
import 'package:church_admin/src/features/data_checks/presentation/utils/data_check_completeness.dart';
import 'package:church_admin/src/features/data_checks/presentation/widgets/data_check_emblem.dart';
import 'package:material_ui/material_ui.dart';

class DataCheckReportHeader extends StatelessWidget {
  static const double _emblemSize = 56;

  final DataCheck dataCheck;

  const DataCheckReportHeader({required this.dataCheck, super.key});

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).dataChecks;
    final textTheme = TextTheme.of(context);

    return Row(
      spacing: 16,
      children: [
        DataCheckEmblem(dataCheck: dataCheck, size: _emblemSize),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                dataCheck.completenessIn(Translations.of(context)),
                style: textTheme.titleMedium,
              ),
              Text(
                dataCheck.userOverride == DataCheckOverride.none
                    ? texts.reportHeader.automaticSource
                    : texts.reportHeader.manualSource,
                style: textTheme.bodySmall,
              ),
              Text(
                texts.reportHeader.passedSummary(
                  passed: dataCheck.passedChecksCount,
                  total: dataCheck.totalChecksCount,
                ),
                style: textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
