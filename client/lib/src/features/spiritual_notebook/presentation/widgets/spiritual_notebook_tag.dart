import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

enum _SpiritualNotebookTagTone { beta, comingSoon }

class SpiritualNotebookTag extends StatelessWidget {
  final _SpiritualNotebookTagTone _tone;

  const SpiritualNotebookTag.beta({super.key})
    : _tone = _SpiritualNotebookTagTone.beta;

  const SpiritualNotebookTag.comingSoon({super.key})
    : _tone = _SpiritualNotebookTagTone.comingSoon;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final notebookColors = SpiritualNotebookColors.of(context);
    final textTheme = TextTheme.of(context);
    final (label, background, foreground, borderSide) = switch (_tone) {
      _SpiritualNotebookTagTone.beta => (
        'بيتا',
        colorScheme.primaryContainer,
        colorScheme.onPrimaryContainer,
        BorderSide.none,
      ),
      _SpiritualNotebookTagTone.comingSoon => (
        'قريبا',
        notebookColors.neutralContainer,
        notebookColors.onNeutralContainer,
        BorderSide(color: notebookColors.neutral),
      ),
    };

    return DecoratedBox(
      key: SpiritualNotebookTagKeys.self,
      decoration: ShapeDecoration(
        color: background,
        shape: StadiumBorder(side: borderSide),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 10,
          vertical: 2,
        ),
        child: Text(
          label,
          key: SpiritualNotebookTagKeys.label,
          style: textTheme.labelSmall?.copyWith(
            color: foreground,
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
