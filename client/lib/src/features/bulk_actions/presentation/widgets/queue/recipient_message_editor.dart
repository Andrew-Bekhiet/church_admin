import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/bulk_actions/domain/models/recipient.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/shared/message_bubble.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class RecipientMessageEditor extends StatefulWidget {
  final Recipient recipient;
  final bool isLocked;
  final bool showsHint;
  final ValueChanged<String> onChanged;
  final VoidCallback onCancelNextChatCountdown;

  const RecipientMessageEditor({
    required this.recipient,
    required this.isLocked,
    required this.showsHint,
    required this.onChanged,
    required this.onCancelNextChatCountdown,
    super.key,
  });

  @override
  State<RecipientMessageEditor> createState() => _RecipientMessageEditorState();
}

class _RecipientMessageEditorState extends State<RecipientMessageEditor> {
  final FocusNode _fieldFocus = FocusNode();
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _fieldFocus.addListener(_stopEditingWhenFocusLeaves);
  }

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).bulkActions;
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
        focusNode: _fieldFocus,
        initialValue: recipient.message,
        maxLines: null,
        decoration: InputDecoration(
          labelText: texts.messageEditor.fieldLabel(
            firstName: recipient.firstName,
          ),
          filled: true,
          fillColor: ColorScheme.of(context).surfaceContainerLowest,
        ),
        onChanged: widget.onChanged,
        onTapOutside: (_) => _fieldFocus.unfocus(),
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
            onTap: _startEditing,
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
                  recipient.isMessageCustomized
                      ? texts.messageEditor.customizedHint(
                          firstName: recipient.firstName,
                        )
                      : texts.messageEditor.hint,
                  key: RecipientMessageEditorKeys.hint,
                  style: hintStyle,
                ),
              ),
            ],
          ),
      ],
    );
  }

  void _startEditing() {
    widget.onCancelNextChatCountdown();
    setState(() => _isEditing = true);
    _fieldFocus.requestFocus();
  }

  void _stopEditingWhenFocusLeaves() {
    if (!_fieldFocus.hasFocus) setState(() => _isEditing = false);
  }

  @override
  void dispose() {
    _fieldFocus.dispose();
    super.dispose();
  }
}

abstract final class RecipientMessageEditorKeys extends WidgetKeys {
  static const Key hint = ValueKey((RecipientMessageEditorKeys, #hint));

  static Key bubbleFor(Person person) =>
      ValueKey((RecipientMessageEditorKeys, #bubbleFor, person.id));

  static Key fieldFor(Person person) =>
      ValueKey((RecipientMessageEditorKeys, #fieldFor, person.id));
}
