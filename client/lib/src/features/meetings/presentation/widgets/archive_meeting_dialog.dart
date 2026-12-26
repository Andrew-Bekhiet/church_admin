import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class ArchiveMeetingDialog extends StatelessWidget {
  final Meeting meeting;

  const ArchiveMeetingDialog({required this.meeting, super.key});

  @override
  Widget build(BuildContext context) {
    return ConfirmationDialog(
      title: 'هل تريد أرشفة الاجتماع؟',
      explanation: [
        if (meeting.hasAutoAttendanceSchedule)
          'لن يظهر عند تسجيل الحضور، وسيتوقف التسجيل التلقائي بالبصمة.'
        else
          'لن يظهر عند تسجيل الحضور.',
        if (meeting.isDefault && meeting.group == null)
          'ستبقى الخدمة بدون اجتماع افتراضي.'
        else if (meeting.isDefault)
          'ستبقى المجموعة بدون اجتماع افتراضي.',
        'يمكنك إلغاء الأرشفة في أي وقت.',
      ].join('\n'),
      confirmLabel: 'أرشفة',
    );
  }
}
