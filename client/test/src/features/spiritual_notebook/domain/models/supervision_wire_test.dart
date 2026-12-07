import 'dart:convert';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pins the supervision wire shapes to the Core's recorded answers.
void main() {
  group('Core supervision answers', () {
    test("a member's rule reads who set it", () {
      final rule = RuleView.fromJson(
        jsonDecode('''
          { "source": "personal",
            "set_by": { "kind": "account", "name": "بيشوي سمير حنا" },
            "effective_date": "2026-12-02",
            "weekdays": [ { "weekday": 0, "items": [ { "key": "bible",
              "type": "count", "target": 3, "core": true } ] } ],
            "offered_items": [], "upcoming": null }
          ''') as Map<String, dynamic>,
      );

      expect(rule.source, RuleSource.personal);
      expect(rule.setByName, 'بيشوي سمير حنا');
      expect(rule.weekdays.single.items.single.isCheck, isFalse);
    });
  });
}
