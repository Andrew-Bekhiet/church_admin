// Fixes the string keys that widget_key_value reports in `<Widget>Keys`
// classes. From packages/church_admin_lints:
//   fvm dart run tool/record_widget_keys.dart ../../client
//   fvm dart run tool/move_declarations_last.dart ../../client
// then format the client. A second run changes nothing.

import 'src/hand_written_dart_files.dart';
import 'src/widget_key_records.dart';

void main(List<String> arguments) => HandWrittenDartFiles(
  arguments.single,
).rewriteEach(const WidgetKeyRecords().recordedIn);
