import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class SpiritualNotebookTag extends StatelessWidget {
  const SpiritualNotebookTag.beta({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);

    return DecoratedBox(
      key: SpiritualNotebookTagKeys.self,
      decoration: ShapeDecoration(
        color: colorScheme.primaryContainer,
        shape: const StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 10,
          vertical: 2,
        ),
        child: Text(
          'بيتا',
          key: SpiritualNotebookTagKeys.label,
          style: textTheme.labelSmall?.copyWith(
            color: colorScheme.onPrimaryContainer,
            fontWeight: FontWeight.w700,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}

abstract final class SpiritualNotebookTagKeys extends WidgetKeys {
  static const Key self = ValueKey((SpiritualNotebookTagKeys, #self));
  static const Key label = ValueKey((SpiritualNotebookTagKeys, #label));
}
