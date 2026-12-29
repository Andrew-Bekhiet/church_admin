import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_spiritual_notebook.dart';

void main() {
  Future<String?> titleOf(WidgetTester tester, ItemReminder reminder) async {
    await SpiritualNotebookTestApp.pump(
      tester,
      ServantItemRemindersCard(
        itemReminders: [reminder],
        onSetItemReminderEnabled: (_, _) {},
      ),
    );

    return tester
        .widget<Text>(
          find.byKey(ServantItemRemindersCardKeys.nameFor(reminder.key)),
        )
        .data;
  }

  testWidgets('a verses reminder is named by its verses', (tester) async {
    expect(
      await titleOf(
        tester,
        const ItemReminder(
          key: 'v_0a0b0c0d',
          enabled: true,
          name: 'إنجيل متى ٥',
        ),
      ),
      'إنجيل متى ٥',
    );
  });

  testWidgets('a verses reminder whose rule was not read is «آيات»', (
    tester,
  ) async {
    expect(
      await titleOf(
        tester,
        const ItemReminder(key: 'v_0a0b0c0d', enabled: true),
      ),
      'آيات',
    );
  });
}
