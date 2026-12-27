import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/message_templates/domain/models/message_template.dart';
import 'package:church_admin/src/features/message_templates/presentation/message_template_editing_controller.dart';
import 'package:church_admin/src/features/message_templates/presentation/widgets/message_template_field.dart';
import 'package:church_admin/src/features/message_templates/presentation/widgets/placeholder_chip.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const label = 'الرسالة للجميع';
  final nameField = PersonFields().name;

  Future<MessageTemplateEditingController> pumpField(
    WidgetTester tester,
    String storedText,
  ) async {
    final controller = MessageTemplateEditingController(
      template: MessageTemplate(text: storedText, fields: [nameField]),
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      TranslationProvider(
        child: MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Material(
              child: MessageTemplateField(label: label, controller: controller),
            ),
          ),
        ),
      ),
    );

    return controller;
  }

  testWidgets("a field's insert button adds its placeholder as a chip", (
    tester,
  ) async {
    final controller = await pumpField(tester, 'كل سنة وانت طيب يا ');
    controller.selection = TextSelection.collapsed(
      offset: controller.text.length,
    );

    await tester.tap(
      find.byKey(MessageTemplateFieldKeys.insertButtonFor(nameField)),
    );
    await tester.pump();

    expect(controller.template.text, 'كل سنة وانت طيب يا {name}');
    expect(
      find.descendant(
        of: find.byKey(MessageTemplateFieldKeys.textField),
        matching: find.byType(PlaceholderChip),
      ),
      findsOneWidget,
    );
  });

  testWidgets("a field's insert button puts its placeholder at the cursor", (
    tester,
  ) async {
    const textBeforeCursor = 'كل سنة وانت طيب يا ';
    const textAfterCursor = '، ربنا يفرح قلبك';
    final controller = await pumpField(
      tester,
      textBeforeCursor + textAfterCursor,
    );
    controller.selection = const TextSelection.collapsed(
      offset: textBeforeCursor.length,
    );

    await tester.tap(
      find.byKey(MessageTemplateFieldKeys.insertButtonFor(nameField)),
    );
    await tester.pump();

    expect(
      controller.template.text,
      textBeforeCursor + MessageTemplate.tokenOf(nameField) + textAfterCursor,
    );
  });

  testWidgets(
    "a field's insert button appends its placeholder when the field has no cursor",
    (tester) async {
      const storedText = 'كل سنة وانت طيب يا ';
      final controller = await pumpField(tester, storedText);
      expect(controller.selection.isValid, isFalse);

      await tester.tap(
        find.byKey(MessageTemplateFieldKeys.insertButtonFor(nameField)),
      );
      await tester.pump();

      expect(
        controller.template.text,
        storedText + MessageTemplate.tokenOf(nameField),
      );
    },
  );

  testWidgets('one backspace after a chip removes the whole placeholder', (
    tester,
  ) async {
    final controller = await pumpField(tester, 'يا {name}');

    await tester.tap(find.byKey(MessageTemplateFieldKeys.textField));
    await tester.pump();
    controller.selection = TextSelection.collapsed(
      offset: controller.text.length,
    );
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    await tester.pump();

    expect(controller.template.text, 'يا ');
  });

  testWidgets('the text field is announced by the label above it', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpField(tester, '');

    expect(
      tester.getSemantics(find.byKey(MessageTemplateFieldKeys.textField)),
      isSemantics(label: label, isTextField: true),
    );
    expect(find.bySemanticsLabel(label), findsOneWidget);
    semantics.dispose();
  });
}
