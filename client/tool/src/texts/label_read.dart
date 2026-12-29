import 'package:analyzer/dart/ast/ast.dart';

import 'label_read_collector.dart';

typedef EnumField = ({String enumName, String field});

/// A read of an enum's label, such as `status.label`.
class LabelRead {
  static List<LabelRead> allIn(AstNode node) {
    final collector = LabelReadCollector();
    node.accept(collector);

    return collector.found;
  }

  final EnumField field;

  /// The whole read, or `null` when only its name could be replaced, as in the
  /// pattern `Gender(:final label)`.
  final Expression? node;
  final Expression? target;

  LabelRead(this.field, {this.node, this.target});
}
