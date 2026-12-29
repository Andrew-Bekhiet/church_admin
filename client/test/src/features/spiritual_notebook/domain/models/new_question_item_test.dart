import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/new_rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_question.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const question = RuleQuestion(
    text: 'موقف حسّيت فيه بربنا؟',
    answerKind: AnswerKind.text,
    visibility: AnswerVisibility.shared,
    countsInPoints: true,
  );

  test("a new question draws past the Core's own keys and a held one", () {
    final drawn = ['000000aa', '1111aaaa', '0a1b2c3d'];
    const held = RuleItem(
      key: 'q_1111aaaa',
      type: CoreItemType.check,
      target: 1,
      core: false,
    );

    final item =
        const NewQuestionItem(
          question,
          days: {CoreWeekday.sunday, CoreWeekday.wednesday},
        ).toRuleItemAmong(
          const [held],
          newKeyHex: () => drawn.removeAt(0),
        );

    expect(
      item,
      const RuleItem(
        key: 'q_0a1b2c3d',
        type: CoreItemType.check,
        target: 1,
        core: false,
        title: 'موقف حسّيت فيه بربنا؟',
        question: question,
      ),
    );
  });
}
