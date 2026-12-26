import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';
import 'package:path/path.dart' as p;
import 'package:universal_io/universal_io.dart';

@immutable
class DataExportFile with Equatable {
  final String path;
  final DateTime lastModified;

  /// Null for a data export, whose file is named after the moment it was made.
  String? get title {
    final name = p.basenameWithoutExtension(path);

    return DateTime.tryParse(name) == null ? name : null;
  }

  @override
  List<Object?> get props => [path, lastModified];

  const DataExportFile({required this.path, required this.lastModified});

  factory DataExportFile.fromFile(File file) => DataExportFile(
    path: file.path,
    lastModified: file.lastModifiedSync(),
  );
}
