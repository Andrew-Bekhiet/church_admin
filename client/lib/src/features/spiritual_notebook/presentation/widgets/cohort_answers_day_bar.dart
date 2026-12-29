import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:material_ui/material_ui.dart';

class CohortAnswersDayBar extends StatelessWidget {
  final String dayName;
  final VoidCallback onDayBefore;

  /// None on the last day there is.
  final VoidCallback? onDayAfter;

  const CohortAnswersDayBar({
    required this.dayName,
    required this.onDayBefore,
    this.onDayAfter,
    super.key,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        dayName,
        key: CohortAnswersDayBarKeys.day,
        textAlign: TextAlign.center,
        style: TextTheme.of(context).titleMedium,
      ),
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        children: [
          TextButton(
            key: CohortAnswersDayBarKeys.dayBefore,
            onPressed: onDayBefore,
            child: const Text('يوم قبل'),
          ),
          TextButton(
            key: CohortAnswersDayBarKeys.dayAfter,
            onPressed: onDayAfter,
            child: const Text('يوم بعد'),
          ),
        ],
      ),
    ],
  );
}

abstract final class CohortAnswersDayBarKeys extends WidgetKeys {
  static const Key day = ValueKey((CohortAnswersDayBarKeys, #day));
  static const Key dayBefore = ValueKey((CohortAnswersDayBarKeys, #dayBefore));
  static const Key dayAfter = ValueKey((CohortAnswersDayBarKeys, #dayAfter));
}
