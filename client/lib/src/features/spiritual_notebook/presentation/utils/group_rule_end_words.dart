import 'package:church_admin/church_admin.dart';

extension GroupRuleEndWords on GroupRule {
  static const String _pastStays = 'الأيام اللي فاتت بتفضل زي ما هي.';

  String endInWords(CairoDay lastDay, {required CairoDay today}) =>
      switch (CairoDay.tryParseWire(startsOn)) {
        final start? when start.daysSince(today) > 0 =>
          lastDay == start
              ? 'القانون لسه ما وصلش لحد، وهيشتغل يوم ${start.dayAndMonth} بس.'
              : 'القانون لسه ما وصلش لحد. هيبدأ يوم ${start.dayAndMonth}، '
                    'وآخر يوم ليه ${lastDay.dayAndMonth}.',
        _ when lastDay == today =>
          'القانون هيخلص النهارده بالليل، ومش هيوصل لحد من بكرة. $_pastStays',
        _ =>
          'القانون هيخلص يوم ${lastDay.dayAndMonth} بالليل، '
              'ومش هيوصل لحد من بعده. $_pastStays',
      };
}
