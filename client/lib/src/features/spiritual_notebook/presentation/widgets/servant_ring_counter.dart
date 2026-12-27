import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/theme/spiritual_notebook_colors.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// A counted item as a ring that fills up to its target, with a big «+»
/// and a «−».
class ServantRingCounter extends StatelessWidget {
  static const double _ringDimension = 80;
  static const double _ringStrokeWidth = 7;
  static const double _completeIconSize = 16;
  static const double _incrementButtonSize = 56;
  static const double _decrementButtonSize = 48;

  final String label;
  final int count;
  final int target;

  /// Who put it in the day («من أبونا»), when a rule from above did.
  final String? note;

  /// Null leaves «+» disabled, as on a day that can no longer be marked.
  final VoidCallback? onIncrement;

  /// Null leaves «−» disabled.
  final VoidCallback? onDecrement;

  const ServantRingCounter({
    required this.label,
    required this.count,
    required this.target,
    required this.onIncrement,
    required this.onDecrement,
    this.note,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);
    final colorScheme = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);
    final notebookColors = SpiritualNotebookColors.of(context);
    final isComplete = count >= target;
    final double progress = target <= 0
        ? (isComplete ? 1 : 0)
        : (count / target).clamp(0, 1).toDouble();
    final ringColor = isComplete ? notebookColors.success : colorScheme.primary;
    final countArabic = count.inArabicDigits;
    final targetArabic = target.inArabicDigits;

    return Card.outlined(
      color: colorScheme.surfaceContainerLowest,
      child: Padding(
        padding: const EdgeInsetsDirectional.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            Semantics(
              key: ServantRingCounterKeys.ringSemantics,
              container: true,
              excludeSemantics: true,
              label: isComplete
                  ? texts.notebookDay.ringCounter.completeSemantics(
                      label: label,
                      count: countArabic,
                      target: targetArabic,
                    )
                  : texts.notebookDay.ringCounter.semantics(
                      label: label,
                      count: countArabic,
                      target: targetArabic,
                    ),
              child: SizedBox.square(
                dimension: _ringDimension,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(
                      child: CircularProgressIndicator(
                        key: ServantRingCounterKeys.ring,
                        value: progress,
                        strokeWidth: _ringStrokeWidth,
                        strokeCap: StrokeCap.round,
                        color: ringColor,
                        backgroundColor: colorScheme.surfaceContainerHighest,
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          countArabic,
                          key: ServantRingCounterKeys.count,
                          style: textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: isComplete
                                ? notebookColors.success
                                : colorScheme.onSurface,
                          ),
                        ),
                        if (isComplete)
                          Icon(
                            Symbols.check,
                            key: ServantRingCounterKeys.completeCheck,
                            size: _completeIconSize,
                            color: notebookColors.success,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Text(
              label,
              key: ServantRingCounterKeys.label,
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (note case final note?)
              Text(
                note,
                key: ServantRingCounterKeys.note,
                style: textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            Text(
              texts.notebook.valueOfGoal(
                value: countArabic,
                goal: targetArabic,
              ),
              key: ServantRingCounterKeys.progressText,
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 12,
              children: [
                IconButton.outlined(
                  key: ServantRingCounterKeys.decrementButton,
                  tooltip: texts.notebookDay.ringCounter.decrease(label: label),
                  onPressed: count > 0 ? onDecrement : null,
                  style: IconButton.styleFrom(
                    minimumSize: const Size.square(_decrementButtonSize),
                    fixedSize: const Size.square(_decrementButtonSize),
                  ),
                  icon: const Icon(Symbols.remove),
                ),
                IconButton.filled(
                  key: ServantRingCounterKeys.incrementButton,
                  tooltip: texts.notebookDay.ringCounter.increase(label: label),
                  onPressed: isComplete ? null : onIncrement,
                  style: IconButton.styleFrom(
                    minimumSize: const Size.square(_incrementButtonSize),
                    fixedSize: const Size.square(_incrementButtonSize),
                  ),
                  icon: const Icon(Symbols.add),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

abstract final class ServantRingCounterKeys extends WidgetKeys {
  static const Key ringSemantics = ValueKey(
    (ServantRingCounterKeys, #ringSemantics),
  );
  static const Key ring = ValueKey((ServantRingCounterKeys, #ring));
  static const Key count = ValueKey((ServantRingCounterKeys, #count));
  static const Key completeCheck = ValueKey(
    (ServantRingCounterKeys, #completeCheck),
  );
  static const Key label = ValueKey((ServantRingCounterKeys, #label));
  static const Key note = ValueKey((ServantRingCounterKeys, #note));
  static const Key progressText = ValueKey(
    (ServantRingCounterKeys, #progressText),
  );
  static const Key incrementButton = ValueKey(
    (ServantRingCounterKeys, #incrementButton),
  );
  static const Key decrementButton = ValueKey(
    (ServantRingCounterKeys, #decrementButton),
  );
}
