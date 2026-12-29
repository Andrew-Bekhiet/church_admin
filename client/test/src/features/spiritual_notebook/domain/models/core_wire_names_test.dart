import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/encouragement_skip_reason.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/notification_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/notification_pref.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/program_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_set_by_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/tree_shape.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/notebook_item_catalog.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/notification_pref_in_words.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('the names the Core sends', () {
    test('of program items', () {
      expect(ProgramItem.values.map((item) => item.key), [
        'prayer_prime',
        'prayer_terce',
        'prayer_sext',
        'prayer_none',
        'prayer_vespers',
        'prayer_compline',
        'prayer_midnight',
        'bible',
        'jesus_prayer',
        'metanoia',
        'fasting',
      ]);
    });

    test('of tree shapes', () {
      expect(TreeShape.values.map((shape) => shape.wireName), [
        'seed',
        'sprout',
        'seedling',
        'young_tree',
        'leafy_tree',
        'big_tree',
        'fruiting_tree',
        'perennial_tree',
      ]);
    });

    test('of notification kinds', () {
      expect(NotificationKind.values.map((kind) => kind.wireName), [
        'tree_reminder',
        'level_up',
        'medal',
        'link',
        'encouragement',
        'rule_changed',
        'level_changed',
        'communion_reminder',
        'confession_reminder',
        'item_reminder',
        'library',
        'edit_request',
        'fast_reminder',
      ]);
    });

    test('of who set a rule', () {
      expect(RuleSetByKind.values.map((kind) => kind.wireName), [
        'program',
        'account',
      ]);
    });

    test('of why an encouragement was skipped', () {
      expect(EncouragementSkipReason.values.map((reason) => reason.wireName), [
        'not_linked',
        'outside_assignment',
      ]);
    });
  });

  group('a name the Core added after this app', () {
    const newName = 'brand_new';

    test('of an item reads as an item of the rule', () {
      expect(NotebookItemCatalog.labelFor(t, newName), 'بند في قانونك');
      expect(NotebookItemCatalog.shortLabelFor(t, newName), 'بند في قانونك');
    });

    test('of a tree shape reads as a new tree', () {
      expect(NotebookItemCatalog.treeShapeLabel(t, newName), 'شجرة جديدة');
    });

    test('of a notification kind has a label and is sent back unchanged', () {
      const pref = NotificationPref(kind: newName, enabled: false);

      expect(pref.labelIn(t), 'تنبيهات تانية');
      expect(pref.toWriteJson(), {'kind': newName, 'enabled': false});
    });
  });
}
