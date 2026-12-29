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
    return AlertDialog(
      title: const Text('اسم الهاتف'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _name,
          decoration: const InputDecoration(hintText: 'مثال: رقم المنزل'),
          validator: (value) => value == null || value.isEmpty
              ? 'برجاء ادخال اسم رقم الهاتف'
              : ref.read(phoneNumberServiceProvider).validate(value)
              ? 'لا يجب ادخال رقم الهاتف هنا'
              : null,
        ),
      ),
      actions: [
        if (widget.canDelete)
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('حذف'),
          ),
        OutlinedButton(
          onPressed: () => _formKey.currentState?.validate() ?? false
              ? Navigator.of(context).pop(_name.text)
              : null,
          child: const Text('حفظ'),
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
