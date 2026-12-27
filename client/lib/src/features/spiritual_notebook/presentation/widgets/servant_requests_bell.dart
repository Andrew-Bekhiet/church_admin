import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class ServantRequestsBell extends StatelessWidget {
  static const int _maxBadgeCount = 9;
  static const double _minTapTarget = 48;

  final int count;
  final VoidCallback? onPressed;

  const ServantRequestsBell({
    required this.count,
    required this.onPressed,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).notebookRequests;
    final colorScheme = ColorScheme.of(context);
    final hasRequests = count > 0;
    final semanticLabel = hasRequests
        ? texts.bell.newRequests(count: count.inArabicDigits)
        : texts.title;

    // The backdrop and colours of HomeModeChip beside it, so the bell reads
    // on the home's hero image.
    return IconButton(
      key: ServantRequestsBellKeys.self,
      constraints: const BoxConstraints(
        minWidth: _minTapTarget,
        minHeight: _minTapTarget,
      ),
      style: IconButton.styleFrom(
        backgroundColor: colorScheme.surfaceContainerHigh,
        foregroundColor: colorScheme.onSurfaceVariant,
      ),
      onPressed: onPressed,
      icon: Semantics(
        label: semanticLabel,
        excludeSemantics: true,
        child: Badge(
          isLabelVisible: hasRequests,
          backgroundColor: colorScheme.error,
          textColor: colorScheme.onError,
          label: Text(
            _badgeLabel(),
            key: ServantRequestsBellKeys.badge,
          ),
          child: const Icon(Symbols.notifications),
        ),
      ),
    );
  }

  String _badgeLabel() => count > _maxBadgeCount
      ? '${_maxBadgeCount.inArabicDigits}+'
      : count.inArabicDigits;
}

abstract final class ServantRequestsBellKeys extends WidgetKeys {
  static const Key self = ValueKey((ServantRequestsBellKeys, #self));
  static const Key badge = ValueKey((ServantRequestsBellKeys, #badge));
}
