import 'package:church_admin/src/features/data_checks/domain/models/data_check.dart';
import 'package:church_admin/src/features/data_checks/domain/models/data_check_override.dart';
import 'package:church_admin/src/features/data_checks/presentation/widgets/data_check_emblem.dart';
import 'package:material_ui/material_ui.dart';

class DataCheckReportHeader extends StatelessWidget {
  static const double _emblemSize = 56;

  final DataCheck dataCheck;

  const DataCheckReportHeader({required this.dataCheck, super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);

    return Row(
      spacing: 16,
      children: [
        DataCheckEmblem(dataCheck: dataCheck, size: _emblemSize),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(dataCheck.completenessLabel, style: textTheme.titleMedium),
              Text(
                dataCheck.userOverride == DataCheckOverride.none
                    ? 'حسب التحقق التلقائي'
                    : 'تم تعديلها يدويًا',
                style: textTheme.bodySmall,
              ),
              Text(
                'اجتاز ${dataCheck.passedChecksCount} من ${dataCheck.totalChecksCount} فحوصات',
                style: textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
