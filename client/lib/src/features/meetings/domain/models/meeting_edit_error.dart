enum MeetingEditError {
  nameRequired('برجاء إدخال اسم الاجتماع'),
  studyYearRequired('اختر السنة الدراسية');

  static String messageOf(MeetingEditError error) => error.message;

  final String message;

  const MeetingEditError(this.message);
}
