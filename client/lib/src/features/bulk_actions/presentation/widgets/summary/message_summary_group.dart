import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/summary/color_dot.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class MessageSummaryGroup extends StatefulWidget {
  final String title;
  final Key titleKey;
  final Color dotColor;
  final List<Widget> rows;
  final Widget? action;
  final bool isHighlighted;
  final bool isFoldable;

  const MessageSummaryGroup({
    required this.title,
    required this.titleKey,
    required this.dotColor,
    required this.rows,
    this.isHighlighted = false,
    this.isFoldable = false,
    this.action,
    super.key,
  });

  @override
  State<MessageSummaryGroup> createState() => _MessageSummaryGroupState();
}

class _MessageSummaryGroupState extends State<MessageSummaryGroup> {
  late bool _isFolded = widget.isFoldable;

  @override
  void didUpdateWidget(MessageSummaryGroup oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isFoldable != oldWidget.isFoldable) {
      _isFolded = widget.isFoldable;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.rows.isEmpty) return const SizedBox.shrink();

    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);
    final header = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        spacing: 10,
        children: [
          ColorDot(size: 10, color: widget.dotColor),
          Expanded(
            child: Text(
              widget.title,
              key: widget.titleKey,
              style: textTheme.titleMedium,
            ),
          ),
          Text(
            widget.rows.length.inArabicDigits,
            key: MessageSummaryGroupKeys.countFor(widget.titleKey),
            style: textTheme.titleMedium,
          ),
          if (widget.isFoldable) ...[
            if (_isFolded)
              Text(
                Translations.of(context).bulkActions.foldIndicator.showAndFix,
                style: textTheme.labelLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            Icon(
              _isFolded ? Symbols.expand_more : Symbols.expand_less,
              color: colorScheme.onSurfaceVariant,
            ),
          ],
        ],
      ),
    );

    return Card.filled(
      color: colorScheme.surfaceContainerLowest,
      margin: const EdgeInsetsDirectional.only(start: 12, end: 12, top: 12),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: widget.isHighlighted
            ? BorderSide(color: colorScheme.primary, width: 2)
            : BorderSide.none,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.isFoldable)
            InkWell(
              key: MessageSummaryGroupKeys.foldToggleFor(widget.titleKey),
              onTap: () => setState(() => _isFolded = !_isFolded),
              child: header,
            )
          else
            header,
          if (!_isFolded) ...[
            if (widget.action case final action?)
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: 16,
                  end: 16,
                  bottom: 8,
                ),
                child: action,
              ),
            ...widget.rows,
          ],
        ],
      ),
    );
  }
}

abstract final class MessageSummaryGroupKeys extends WidgetKeys {
  static Key countFor(Key titleKey) =>
      ValueKey((MessageSummaryGroupKeys, #countFor, titleKey));

  static Key foldToggleFor(Key titleKey) =>
      ValueKey((MessageSummaryGroupKeys, #foldToggleFor, titleKey));
}
