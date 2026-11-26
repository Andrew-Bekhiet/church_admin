import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class RecipientMessageEditor extends StatefulWidget {
  final Recipient recipient;
  final bool isLocked;
  final bool showsHint;
  final ValueChanged<String> onChanged;

  const RecipientMessageEditor({
    required this.recipient,
    required this.isLocked,
    required this.showsHint,
    required this.onChanged,
    super.key,
  });

  @override
  State<RecipientMessageEditor> createState() => _RecipientMessageEditorState();
}

class _RecipientMessageEditorState extends State<RecipientMessageEditor> {
  bool _isEditing = false;

  @override
  Widget build(BuildContext context) {
    final recipient = widget.recipient;
    final person = recipient.person;

    if (widget.isLocked) {
      return MessageBubble(
        key: RecipientMessageEditorKeys.bubbleFor(person),
        isDimmed: true,
        child: Text(recipient.message),
      );
    }

    if (_isEditing) {
      return TextFormField(
        key: RecipientMessageEditorKeys.fieldFor(person),
        initialValue: recipient.message,
        autofocus: true,
        maxLines: null,
        decoration: InputDecoration(
          labelText: 'رسالة ${recipient.firstName} فقط',
          filled: true,
          fillColor: ColorScheme.of(context).surfaceContainerLowest,
        ),
        onChanged: widget.onChanged,
      );
    }

    final hintStyle = TextTheme.of(context).bodySmall?.copyWith(
      color: ColorScheme.of(context).onSecondaryContainer,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        Semantics(
          button: true,
          child: GestureDetector(
            key: RecipientMessageEditorKeys.bubbleFor(person),
            onTap: () => setState(() => _isEditing = true),
            child: MessageBubble(child: Text(recipient.message)),
          ),
        ),
        if (widget.showsHint)
          Row(
            spacing: 6,
            children: [
              Icon(Symbols.edit, size: 16, color: hintStyle?.color),
              Expanded(
                child: Text(
                  recipient.isMessageEdited
                      ? 'عُدّلت لـ${recipient.firstName} فقط — المس للتعديل'
                      : 'المس الرسالة لتعديلها لهذا الشخص فقط',
                  key: RecipientMessageEditorKeys.hint,
                  style: hintStyle,
                ),
              ),
            ],
          ),
      ],
    );
  }
}

abstract final class RecipientMessageEditorKeys extends WidgetKeys {
  static const Key hint = ValueKey((RecipientMessageEditorKeys, #hint));

  static Key bubbleFor(Person person) =>
      ValueKey((RecipientMessageEditorKeys, #bubbleFor, person.id));

  static Key fieldFor(Person person) =>
      ValueKey((RecipientMessageEditorKeys, #fieldFor, person.id));
}
