import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class PhoneFieldNameDialog extends ConsumerStatefulWidget {
  final bool canDelete;
  final String? initialName;

  const PhoneFieldNameDialog({
    required this.canDelete,
    required this.initialName,
    super.key,
  });

  @override
  ConsumerState<PhoneFieldNameDialog> createState() =>
      _PhoneFieldNameDialogState();
}

class _PhoneFieldNameDialogState extends ConsumerState<PhoneFieldNameDialog> {
  late final _name = TextEditingController(text: widget.initialName);
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).contacts;

    return AlertDialog(
      title: Text(texts.nameDialog.title),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _name,
          decoration: InputDecoration(hintText: texts.nameDialog.hint),
          validator: (value) => value == null || value.isEmpty
              ? texts.nameDialog.nameRequired
              : ref.read(phoneNumberServiceProvider).validate(value)
              ? texts.nameDialog.mustNotBePhoneNumber
              : null,
        ),
      ),
      actions: [
        if (widget.canDelete)
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(texts.nameDialog.delete),
          ),
        OutlinedButton(
          onPressed: () => _formKey.currentState?.validate() ?? false
              ? Navigator.of(context).pop(_name.text)
              : null,
          child: Text(texts.nameDialog.save),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }
}
