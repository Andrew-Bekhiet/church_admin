import 'package:analysis_server_plugin/edit/change_builder/change_builder.dart';
import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analysis_server_plugin/edit/dart/dart_fix_kind_priority.dart';
import 'package:analysis_server_plugin/edit/fix/fix.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/source/source_range.dart';

class RemoveDocCommentFix extends ParsedCorrectionProducer {
  static const _message = 'Remove the doc comment';

  @override
  FixKind get fixKind => const FixKind(
    'church_admin_lints.fix.doc_comment_on_private_member',
    DartFixKindPriority.standard,
    _message,
  );

  @override
  FixKind get multiFixKind => const FixKind(
    'church_admin_lints.fix.multi.doc_comment_on_private_member',
    DartFixKindPriority.standard,
    '$_message from every private declaration in the file',
  );

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.automatically;

  RemoveDocCommentFix({required super.context});

  @override
  Future<void> compute(ChangeBuilder builder) async {
    final comment = node.thisOrAncestorOfType<Comment>();
    final declaration = comment?.parent;
    if (comment == null || declaration is! AnnotatedNode) return;

    final codeStart = switch (declaration.metadata) {
      NodeList(isEmpty: false, :final first) => first.offset,
      _ => declaration.firstTokenAfterCommentAndMetadata.offset,
    };
    await builder.addDartFileEdit(
      file,
      (builder) => builder.addDeletion(
        SourceRange(comment.offset, codeStart - comment.offset),
      ),
    );
  }
}
