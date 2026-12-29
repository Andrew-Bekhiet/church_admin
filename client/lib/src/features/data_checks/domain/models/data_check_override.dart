enum DataCheckOverride {
  none,
  markedComplete,
  markedIncomplete;

  bool? get asBoolean => switch (this) {
    none => null,
    markedComplete => true,
    markedIncomplete => false,
  };

  static DataCheckOverride fromBoolean(bool? value) => switch (value) {
    null => none,
    true => markedComplete,
    false => markedIncomplete,
  };
}
