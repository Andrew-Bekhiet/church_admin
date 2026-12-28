import 'package:church_admin/church_admin.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class VerseSplitPreview extends StatelessWidget {
  static const String _locale = 'ar_EG';

  final VerseSplitState state;
  final VoidCallback onRetry;

  const VerseSplitPreview({
    required this.state,
    required this.onRetry,
    super.key,
  });

  @override
  Widget build(BuildContext context) => switch (state) {
    VerseSplitNotAsked() => const SizedBox.shrink(),
    VerseSplitAsking() => const Center(
      child: ServantInlineProgress(
        progressKey: VerseSplitPreviewKeys.asking,
        dimension: 24,
      ),
    ),
    VerseSplitCounted(:final split) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'الإصحاح فيه ${_versesOf(split.verseCount)}',
          key: VerseSplitPreviewKeys.verseCount,
        ),
        if (CairoDay.tryParseWire(split.lastDay) case final last?)
          Text(
            'هيخلص يوم ${last.dayAndMonth}',
            key: VerseSplitPreviewKeys.lastDay,
          ),
      ],
    ),
    VerseSplitFailed(:final error) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AnnouncedErrorText(switch (error) {
          CoreValidationException() =>
            'مش هينفع تتقسم كده. غيّر الإصحاح أو عدد الآيات أو الأيام.',
          _ => error.userMessage,
        }, textKey: VerseSplitPreviewKeys.error),
        if (!error.isRefusal)
          TextButton(
            key: VerseSplitPreviewKeys.retry,
            style: TextButton.styleFrom(
              foregroundColor: ColorScheme.of(context).onSurface,
            ),
            onPressed: onRetry,
            child: const Text('جرّب تاني'),
          ),
      ],
    ),
  };

  String _versesOf(int count) => Intl.plural(
    count,
    one: 'آية واحدة',
    two: 'آيتين',
    few: '${count.inArabicDigits} آيات',
    other: '${count.inArabicDigits} آية',
    locale: _locale,
  );
}

abstract final class VerseSplitPreviewKeys extends WidgetKeys {
  static const Key asking = ValueKey((VerseSplitPreviewKeys, #asking));
  static const Key verseCount = ValueKey((VerseSplitPreviewKeys, #verseCount));
  static const Key lastDay = ValueKey((VerseSplitPreviewKeys, #lastDay));
  static const Key error = ValueKey((VerseSplitPreviewKeys, #error));
  static const Key retry = ValueKey((VerseSplitPreviewKeys, #retry));
}
