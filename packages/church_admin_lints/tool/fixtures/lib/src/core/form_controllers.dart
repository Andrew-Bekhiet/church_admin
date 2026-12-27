class AdvancedFieldController<T> {
  final T fieldValue;

  const AdvancedFieldController(this.fieldValue);
}

class AdvancedFormController {
  void registerFields(List<AdvancedFieldController<Object?>> fields) {}
}
