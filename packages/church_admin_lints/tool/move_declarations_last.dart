// Fixes dispose_last and widget_keys_last. From packages/church_admin_lints:
//   fvm dart run tool/move_declarations_last.dart ../../client
// then format the client. A second run changes nothing.

import 'src/hand_written_dart_files.dart';
import 'src/last_declarations.dart';

void main(List<String> arguments) => HandWrittenDartFiles(
  arguments.single,
).rewriteEach(const LastDeclarations().movedLastIn);
