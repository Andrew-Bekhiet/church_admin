enum AttendanceRecordingMode {
  recording,
  withoutRight,
  viewingOldDay,
  editingOldDay;

  bool get canRecordAttendance => switch (this) {
    recording || editingOldDay => true,
    withoutRight || viewingOldDay => false,
  };

  bool get canRecordCommunion => this != viewingOldDay;

  bool get offersOldDayEditing =>
      this == viewingOldDay || this == editingOldDay;
}
