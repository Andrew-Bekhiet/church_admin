import 'package:church_admin/src/features/data_checks/domain/models/data_check.dart';
import 'package:church_admin/src/features/data_checks/presentation/widgets/data_check_emblem.dart';
import 'package:church_admin/src/features/data_checks/presentation/widgets/data_check_report_dialog.dart';
import 'package:material_ui/material_ui.dart';

class DataCheckIndicator extends StatelessWidget {
  static const double _emblemSize = 20;

  final DataCheck dataCheck;
  final bool canChangeDataCheck;

  const DataCheckIndicator({
    required this.dataCheck,
    required this.canChangeDataCheck,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      visualDensity: VisualDensity.compact,
      onPressed: () => DataCheckReportDialog.show(
        context,
        dataCheck: dataCheck,
        canChangeDataCheck: canChangeDataCheck,
      ),
      icon: DataCheckEmblem(dataCheck: dataCheck, size: _emblemSize),
    );
  }
}
