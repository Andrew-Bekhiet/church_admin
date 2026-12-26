enum AttendanceRecordingMode {
  recording,
  withoutRight,
  viewingOldDay,
  editingOldDay;

  bool get canRecordAttendance => this == recording || this == editingOldDay;

  bool get canRecordCommunion => this != viewingOldDay;

  bool get offersOldDayEditing =>
      this == viewingOldDay || this == editingOldDay;
}
