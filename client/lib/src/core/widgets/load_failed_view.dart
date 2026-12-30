import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:material_ui/material_ui.dart';

class LoadFailedView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const LoadFailedView({
    required this.message,
    required this.onRetry,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          Text(message),
          FilledButton(
            key: LoadFailedViewKeys.retryButton,
            onPressed: onRetry,
            child: Text(Translations.of(context).core.loadFailedView.retry),
          ),
        ],
      ),
    );
  }
}

abstract final class LoadFailedViewKeys extends WidgetKeys {
  static const Key retryButton = ValueKey((LoadFailedViewKeys, #retryButton));
}
