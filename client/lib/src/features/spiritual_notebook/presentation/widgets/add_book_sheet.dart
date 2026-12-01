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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text('ضيف كتاب للمكتبة', style: textTheme.titleLarge),
          TextField(
            controller: _driveController,
            textDirection: TextDirection.ltr,
            decoration: const InputDecoration(
              labelText: 'لينك الكتاب من جوجل درايف',
              hintText: 'https://drive.google.com/file/d/...',
              border: OutlineInputBorder(),
            ),
          ),
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(
              labelText: 'اسم الكتاب',
              border: OutlineInputBorder(),
            ),
          ),
          TextField(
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
                child: TextField(
                  controller: _categoryController,
                  decoration: const InputDecoration(
                    labelText: 'التصنيف (اختياري)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              Expanded(
                child: TextField(
                  controller: _pagesController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'عدد الصفحات',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
          TextField(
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
    );
  }

  void _submit() {
    final title = _titleController.text.trim();
    final driveUrl = _driveController.text.trim();
    if (title.isEmpty || driveUrl.isEmpty) return;

    Navigator.of(context).pop(
      AddBookSheetResult(
        title: title,
        driveUrl: driveUrl,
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
