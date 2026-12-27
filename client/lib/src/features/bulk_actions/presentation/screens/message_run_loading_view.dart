import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/shared/message_run_app_bar.dart';
import 'package:material_ui/material_ui.dart';

typedef _SkeletonBlockSize = ({double height, double widthFactor});

class MessageRunLoadingView extends StatelessWidget {
  static const List<_SkeletonBlockSize> _skeletonCardBlockSizes = [
    (height: 18, widthFactor: 0.4),
    (height: 96, widthFactor: 1),
    (height: 14, widthFactor: 0.7),
  ];
  static const List<double> _rowBlockHeights = [52, 52];

  final String title;
  final int selectedCount;

  const MessageRunLoadingView({
    required this.title,
    required this.selectedCount,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).bulkActions;
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);
    final blockDecoration = ShapeDecoration(
      color: colorScheme.secondaryContainer,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(8)),
      ),
    );

    return Scaffold(
      appBar: MessageRunAppBar(
        title: title,
        selectedCount: selectedCount,
        onCancel: () => Navigator.of(context).pop(),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        children: [
          Row(
            spacing: 12,
            children: [
              const SizedBox.square(
                dimension: 28,
                child: CircularProgressIndicator(),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      texts.loading.title,
                      style: textTheme.titleMedium,
                    ),
                    Text(
                      texts.loading.subtitle,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: colorScheme.surfaceContainerLowest,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 14,
                    children: [
                      for (final (:height, :widthFactor)
                          in _skeletonCardBlockSizes)
                        FractionallySizedBox(
                          widthFactor: widthFactor,
                          child: SizedBox(
                            height: height,
                            child: DecoratedBox(decoration: blockDecoration),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          ExcludeSemantics(
            child: Column(
              spacing: 10,
              children: [
                for (final height in _rowBlockHeights)
                  SizedBox(
                    height: height,
                    width: double.infinity,
                    child: DecoratedBox(decoration: blockDecoration),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
