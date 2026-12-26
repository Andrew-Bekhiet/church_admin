enum MeetingEditError {
  nameRequired('برجاء إدخال اسم الاجتماع'),
  studyYearRequired('اختر السنة الدراسية'),
  weekdayRequired('اختر يوم الاجتماع'),
  windowTimesRequired('أدخل وقت البداية ووقت النهاية'),
  windowMustEndAfterItStarts(
    'وقت النهاية يجب أن يكون بعد وقت البداية في نفس اليوم',
  ),
  communionOverlapsAttendance('وقت التناول لا يمكن أن يتداخل مع وقت الحضور');

  static String messageOf(MeetingEditError error) => error.message;

  final String message;

  const MeetingEditError(this.message);
}
