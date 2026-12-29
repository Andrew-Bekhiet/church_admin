import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_audience.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_mode.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_version.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/group_rule_end_words.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  const today = CairoDay(year: 2026, month: 12, day: 10);
  const laterStart = CairoDay(year: 2026, month: 12, day: 20);

  setUpAll(() => initializeDateFormatting('ar_EG'));

  GroupRule ruleStarting(String startsOn) => GroupRule(
    id: 'rule-1',
    cohortId: 'cohort-1',
    cohortName: 'فصل رابعة',
    audiences: const [GroupAudience.members],
    mode: GroupRuleMode.add,
    startsOn: startsOn,
    canEdit: true,
    reaches: 28,
    current: GroupRuleVersion(effectiveDate: startsOn, weekdays: const []),
  );

  test('ending today says it stops tonight and the past days stay', () {
    expect(
      ruleStarting('2026-12-01').endInWords(today, today: today),
      'القانون هيخلص النهارده بالليل، ومش هيوصل لحد من بكرة. '
      'الأيام اللي فاتت بتفضل زي ما هي.',
    );
  });

  test('ending on a later day names it', () {
    expect(
      ruleStarting('2026-12-01').endInWords(
        const CairoDay(year: 2026, month: 12, day: 15),
        today: today,
      ),
      'القانون هيخلص يوم ١٥ ديسمبر بالليل، ومش هيوصل لحد من بعده. '
      'الأيام اللي فاتت بتفضل زي ما هي.',
    );
  });

  test('where the class answers questions, the answers stay too', () {
    expect(
      ruleStarting('2026-12-01').endInWords(
        today,
        today: today,
        keepsAnswers: true,
      ),
      'القانون هيخلص النهارده بالليل، ومش هيوصل لحد من بكرة. '
      'الأيام اللي فاتت والإجابات بتفضل زي ما هي.',
    );
  });

  test('a rule that has not started says it has reached nobody yet', () {
    expect(
      ruleStarting(laterStart.wire).endInWords(
        const CairoDay(year: 2026, month: 12, day: 25),
        today: today,
      ),
      'القانون لسه ما وصلش لحد. هيبدأ يوم ٢٠ ديسمبر، '
      'وآخر يوم ليه ٢٥ ديسمبر.',
    );
  });

  test('a rule ended on its first day, before it starts, runs that day '
      'only', () {
    expect(
      ruleStarting(laterStart.wire).endInWords(laterStart, today: today),
      'القانون لسه ما وصلش لحد، وهيشتغل يوم ٢٠ ديسمبر بس.',
    );
  });
}
