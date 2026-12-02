import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class AddBookSheet extends StatefulWidget {
  static Future<AddBookSheetResult?> show(BuildContext context) =>
      showModalBottomSheet<AddBookSheetResult>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (context) => const AddBookSheet(),
      );

  const AddBookSheet({super.key});

  @override
  State<AddBookSheet> createState() => _AddBookSheetState();
}

class _AddBookSheetState extends State<AddBookSheet> {
  final _formKey = GlobalKey<FormState>();
  final _driveController = TextEditingController();
  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  final _categoryController = TextEditingController();
  final _pagesController = TextEditingController();
  final _noteController = TextEditingController();
  bool _notify = true;

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SingleChildScrollView(
      padding: EdgeInsetsDirectional.only(
        start: 20,
        top: 4,
        end: 20,
        bottom: 24 + bottomInset,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Text('ضيف كتاب للمكتبة', style: textTheme.titleLarge),
            TextFormField(
              key: AddBookSheetKeys.driveUrlField,
              controller: _driveController,
              textDirection: TextDirection.ltr,
              validator: _validateDriveUrl,
              decoration: const InputDecoration(
                labelText: 'لينك الكتاب من جوجل درايف',
                hintText: 'https://drive.google.com/file/d/...',
                border: OutlineInputBorder(),
              ),
            ),
            TextFormField(
              key: AddBookSheetKeys.titleField,
              controller: _titleController,
              validator: _validateTitle,
              decoration: const InputDecoration(
                labelText: 'اسم الكتاب',
                border: OutlineInputBorder(),
              ),
            ),
            TextFormField(
              controller: _authorController,
              decoration: const InputDecoration(
                labelText: 'الكاتب (اختياري)',
                border: OutlineInputBorder(),
              ),
            ),
            Row(
              spacing: 10,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _categoryController,
                    decoration: const InputDecoration(
                      labelText: 'التصنيف (اختياري)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                Expanded(
                  child: TextFormField(
                    key: AddBookSheetKeys.pagesField,
                    controller: _pagesController,
                    keyboardType: TextInputType.number,
                    validator: _validatePages,
                    decoration: const InputDecoration(
                      labelText: 'عدد الصفحات',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            TextFormField(
              controller: _noteController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'كلمة للمخدومين (اختياري)',
                border: OutlineInputBorder(),
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsetsDirectional.zero,
              title: const Text('ابعتلهم إشعار'),
              subtitle: const Text('«في كتاب جديد في المكتبة»'),
              value: _notify,
              onChanged: (value) => setState(() => _notify = value),
            ),
            Row(
              spacing: 10,
              children: [
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    key: AddBookSheetKeys.submitButton,
                    onPressed: _submit,
                    child: const Text('ضيف الكتاب'),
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
      ),
    );
  }

  String? _validateTitle(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'اكتب عنوان الكتاب';
    }

    return null;
  }

  String? _validateDriveUrl(String? value) {
    final trimmed = value?.trim() ?? '';
    final uri = Uri.tryParse(trimmed);
    if (trimmed.isEmpty ||
        uri == null ||
        uri.scheme != 'https' ||
        uri.host.isEmpty) {
      return 'اكتب رابط https صحيح للكتاب';
    }

    return null;
  }

  String? _validatePages(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    final parsed = int.tryParse(trimmed);
    if (parsed == null || parsed <= 0) {
      return 'اكتب رقم صفحات صحيح';
    }

    return null;
  }

  void _submit() {
    if (_formKey.currentState?.validate() != true) return;

    Navigator.of(context).pop(
      AddBookSheetResult(
        title: _titleController.text.trim(),
        driveUrl: _driveController.text.trim(),
        author: _authorController.text.trim(),
        category: _categoryController.text.trim(),
        pages: int.tryParse(_pagesController.text.trim()),
        note: _noteController.text.trim(),
        notify: _notify,
      ),
    );
  }

  @override
  void dispose() {
    _driveController.dispose();
    _titleController.dispose();
    _authorController.dispose();
    _categoryController.dispose();
    _pagesController.dispose();
    _noteController.dispose();

    super.dispose();
  }
}

abstract final class AddBookSheetKeys extends WidgetKeys {
  static const Key titleField = ValueKey((AddBookSheetKeys, #titleField));
  static const Key driveUrlField = ValueKey((AddBookSheetKeys, #driveUrlField));
  static const Key pagesField = ValueKey((AddBookSheetKeys, #pagesField));
  static const Key submitButton = ValueKey((AddBookSheetKeys, #submitButton));
}
