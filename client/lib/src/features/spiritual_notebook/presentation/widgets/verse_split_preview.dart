import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/verse_split_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/cairo_day_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/core_api_exception_user_message.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/retryable_error_text.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_inline_progress.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class VerseSplitPreview extends StatelessWidget {
  static const String _locale = 'ar_EG';

  final VerseSplitState state;
  final VoidCallback onRetry;

  /// The last day of the rule that holds the split, when it has one.
  final CairoDay? endsOn;

  const VerseSplitPreview({
    required this.state,
    required this.onRetry,
    this.endsOn,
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
            switch (endsOn) {
              final end? when last.daysSince(end) > 0 =>
                end.ruleEndBeforeChapterFrom(CairoDay.today()),
              _ => 'هيخلص يوم ${last.dayInWordsFrom(CairoDay.today())}',
            },
            key: VerseSplitPreviewKeys.lastDay,
          ),
      ],
    ),
    VerseSplitFailed(:final error) => RetryableErrorText(
      message: switch (error) {
        CoreValidationException() =>
          'مش هينفع تتقسم كده. غيّر الإصحاح أو عدد الآيات أو الأيام.',
        _ => error.userMessage,
      },
      textKey: VerseSplitPreviewKeys.error,
      retryKey: VerseSplitPreviewKeys.retry,
      onRetry: error.isRefusal ? null : onRetry,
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
