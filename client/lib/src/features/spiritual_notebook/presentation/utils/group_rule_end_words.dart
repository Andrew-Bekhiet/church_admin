import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/cairo_day_in_words.dart';

extension GroupRuleEndWords on GroupRule {
  String endInWords(
    CairoDay lastDay, {
    required CairoDay today,
    bool keepsAnswers = false,
  }) {
    final pastStays = keepsAnswers
        ? 'الأيام اللي فاتت والإجابات بتفضل زي ما هي.'
        : 'الأيام اللي فاتت بتفضل زي ما هي.';

    return switch (CairoDay.tryParseWire(startsOn)) {
      final start? when start.daysSince(today) > 0 =>
        lastDay == start
            ? 'القانون لسه ما وصلش لحد، وهيشتغل يوم ${start.dayInWordsFrom(today)} بس.'
            : 'القانون لسه ما وصلش لحد. هيبدأ يوم ${start.dayInWordsFrom(today)}، '
                  'وآخر يوم ليه ${lastDay.dayInWordsFrom(today)}.',
      _ when lastDay == today =>
        'القانون هيخلص النهارده بالليل، ومش هيوصل لحد من بكرة. $pastStays',
      _ =>
        'القانون هيخلص يوم ${lastDay.dayInWordsFrom(today)} بالليل، '
            'ومش هيوصل لحد من بعده. $pastStays',
    };
  }
}
