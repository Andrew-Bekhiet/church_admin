import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

/// Writes an encouragement; gives back its text (empty: the stage's
/// template), or null when the servant goes back.
class EncouragementSheet extends StatefulWidget {
  static const List<String> presetIdeas = [
    'وحشتنا يا بطل، مستنيينك تكمّل يومك النهارده',
    'ربنا يباركك ويقوّيك، شجعتنا بمواظبتك الجميلة',
    'صلواتك وحشتنا، ابدأ النهارده حتى لو بصلاة صغيرة',
  ];

  static Future<String?> show(
    BuildContext context, {
    required String recipient,
  }) => showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => EncouragementSheet(recipient: recipient),
  );

  /// Who it goes to, as the title names him (a first name, or a group).
  final String recipient;

  const EncouragementSheet({required this.recipient, super.key});

  @override
  State<EncouragementSheet> createState() => _EncouragementSheetState();
}

class _EncouragementSheetState extends State<EncouragementSheet> {
  final _form = ServantMessageFormController(
    maxLength: ServantMessageFormController.encouragementMaxLength,
  );

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SingleChildScrollView(
      padding: EdgeInsetsDirectional.only(
        start: 20,
        top: 4,
        end: 20,
        bottom: 20 + bottomInset,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text('تشجيع لـ ${widget.recipient}', style: textTheme.titleLarge),
          Text(
            'هتوصله في الإشعارات، وأوّلها اسمه.',
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          for (final (index, idea) in EncouragementSheet.presetIdeas.indexed)
            OutlinedButton(
              key: EncouragementSheetKeys.presetFor(index),
              onPressed: () => _form.text.setValue(idea),
              style: OutlinedButton.styleFrom(
                alignment: AlignmentDirectional.centerStart,
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
              ),
              child: Text(idea),
            ),
          AdvancedTextInput<ServantMessageError>(
            key: EncouragementSheetKeys.textField,
            field: _form.text,
            translateError: ServantMessageError.messageOf,
            labelText: 'أو اكتب بكلامك',
            maxLength: ServantMessageFormController.encouragementMaxLength,
            maxLines: 3,
          ),
          Row(
            spacing: 10,
            children: [
              Expanded(
                flex: 2,
                child: FilledButton(
                  key: EncouragementSheetKeys.sendButton,
                  onPressed: () => unawaited(_send()),
                  child: const Text('ابعت'),
                ),
              ),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('رجوع'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _send() async {
    if (!await _form.validate() || !mounted) return;
    Navigator.of(context).pop(_form.trimmedText ?? '');
  }

  @override
  void dispose() {
    _form.dispose();

    super.dispose();
  }
}

abstract final class EncouragementSheetKeys extends WidgetKeys {
  static const Key textField = ValueKey((EncouragementSheetKeys, #textField));
  static const Key sendButton = ValueKey((EncouragementSheetKeys, #sendButton));

  static Key presetFor(int index) =>
      ValueKey((EncouragementSheetKeys, #presetFor, index));
}
