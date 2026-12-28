import 'package:church_admin/church_admin.dart';

extension GroupRuleEndWords on GroupRule {
  static const String _pastStays = 'الأيام اللي فاتت بتفضل زي ما هي.';

  String endInWords(
    CairoDay lastDay, {
    required CairoDay today,
  }) => switch (CairoDay.tryParseWire(startsOn)) {
    final start? when start.daysSince(today) > 0 =>
      lastDay == start
          ? 'القانون لسه ما وصلش لحد، وهيشتغل يوم ${start.dayInWordsFrom(today)} بس.'
          : 'القانون لسه ما وصلش لحد. هيبدأ يوم ${start.dayInWordsFrom(today)}، '
                'وآخر يوم ليه ${lastDay.dayInWordsFrom(today)}.',
    _ when lastDay == today =>
      'القانون هيخلص النهارده بالليل، ومش هيوصل لحد من بكرة. $_pastStays',
    _ =>
      'القانون هيخلص يوم ${lastDay.dayInWordsFrom(today)} بالليل، '
          'ومش هيوصل لحد من بعده. $_pastStays',
  };
}
