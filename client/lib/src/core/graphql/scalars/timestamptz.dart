DateTime tstzFromString(dynamic data) =>
    DateTime.parse(data as String).toLocal();
String tstzToString(DateTime date) => date.toUtc().toIso8601String();
