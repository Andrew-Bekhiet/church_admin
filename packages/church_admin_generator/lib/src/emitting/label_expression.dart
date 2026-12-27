import 'package:church_admin_generator/src/model/label.dart';
import 'package:code_builder/code_builder.dart';

extension LabelExpression on Label {
  Expression get expression => switch (this) {
    LiteralLabel(:final value) => literalString(value),
    TextLabel(:final path) => refer('t').property(path),
  };
}
