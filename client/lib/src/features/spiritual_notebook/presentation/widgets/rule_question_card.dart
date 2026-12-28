import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class RuleQuestionCard extends StatelessWidget {
  static const double _edgeWidth = 4;

  final RuleEntry entry;
  final List<RuleTag> tags;
  final VoidCallback? onTap;

  const RuleQuestionCard({
    required this.entry,
    required this.tags,
    this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final item = entry.item;

    return Card.outlined(
      key: RuleQuestionCardKeys.selfFor(item.key),
      margin: EdgeInsets.zero,
      color: ColorScheme.of(context).surfaceContainerLowest,
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        button: onTap != null,
        child: InkWell(
          onTap: onTap,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: BorderDirectional(
                start: BorderSide(
                  color: SpiritualNotebookColors.of(context).warning,
                  width: _edgeWidth,
                ),
              ),
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.only(
                start: 16,
                top: 12,
                end: 12,
                bottom: 12,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  Text(
                    item.name,
                    key: RuleQuestionCardKeys.textFor(item.key),
                    style: TextTheme.of(context).bodyLarge,
                  ),
                  if (tags.isNotEmpty)
                    Wrap(spacing: 6, runSpacing: 6, children: tags),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

abstract final class RuleQuestionCardKeys extends WidgetKeys {
  static Key selfFor(String itemKey) =>
      ValueKey((RuleQuestionCardKeys, #selfFor, itemKey));
  static Key textFor(String itemKey) =>
      ValueKey((RuleQuestionCardKeys, #textFor, itemKey));
}
