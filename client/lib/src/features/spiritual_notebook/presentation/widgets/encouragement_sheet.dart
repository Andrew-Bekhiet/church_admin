import 'package:material_ui/material_ui.dart';

class EncouragementSheet extends StatefulWidget {
  static const List<String> presetIdeas = [
    'وحشتنا يا بطل، مستنيينك تكمّل يومك النهارده',
    'ربنا يباركك ويقوّيك، شجعتنا بمواظبتك الجميلة',
    'صلواتك وحشتنا، ابدأ النهارده حتى لو بصلاة صغيرة',
  ];

  static Future<String?> show(
    BuildContext context, {
    required String firstName,
  }) => showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => EncouragementSheet(firstName: firstName),
  );

  final String firstName;

  const EncouragementSheet({required this.firstName, super.key});

  @override
  State<EncouragementSheet> createState() => _EncouragementSheetState();
}

class _EncouragementSheetState extends State<EncouragementSheet> {
  final TextEditingController _controller = TextEditingController();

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
          Text('تشجيع لـ ${widget.firstName}', style: textTheme.titleLarge),
          Text(
            'هتوصله في الإشعارات، وأوّلها اسمه.',
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          for (final idea in EncouragementSheet.presetIdeas)
            OutlinedButton(
              onPressed: () {
                setState(() => _controller.text = idea);
              },
              style: OutlinedButton.styleFrom(
                alignment: AlignmentDirectional.centerStart,
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
              ),
              child: Text(idea),
            ),
          TextField(
            controller: _controller,
            maxLength: 200,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'أو اكتب بكلامك',
              border: OutlineInputBorder(),
            ),
          ),
          Row(
            spacing: 10,
            children: [
              Expanded(
                flex: 2,
                child: FilledButton(
                  onPressed: () =>
                      Navigator.of(context).pop(_controller.text.trim()),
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

  @override
  void dispose() {
    _controller.dispose();

    super.dispose();
  }
}
