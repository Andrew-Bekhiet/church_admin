import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/data_checks/domain/models/data_check_detail.dart';
import 'package:church_admin/src/features/data_checks/presentation/data_check_colors.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class DataCheckDetailRow extends StatelessWidget {
  final DataCheckDetail detail;

  DataCheckDetailRow({required this.detail})
    : super(key: DataCheckDetailRowKeys.selfFor(detail));

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).dataChecks;

    return Row(
      spacing: 12,
      children: [
        Icon(
          detail.passed ? Symbols.check_circle : Symbols.cancel,
          semanticLabel: detail.passed
              ? texts.detailRow.passed
              : texts.detailRow.failed,
          fill: 1,
          color: detail.passed
              ? DataCheckColors.of(context).complete
              : ColorScheme.of(context).error,
        ),
        Expanded(child: Text(texts.rule(context: detail.check))),
      ],
    );
  }
}

abstract final class DataCheckDetailRowKeys extends WidgetKeys {
  static Key selfFor(DataCheckDetail detail) =>
      ValueKey((DataCheckDetailRowKeys, #selfFor, detail));
}
