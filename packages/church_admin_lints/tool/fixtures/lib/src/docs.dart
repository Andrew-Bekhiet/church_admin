class Docs {
  /// Explains why a retried save sends the same id.
  final int count = 0;

  // expect_lint: doc_comment_on_private_member
  /// Holds the hidden count.
  final int _hidden = 0;

  // A plain comment may say why.
  final int _retries = 3;

  Docs();

  // expect_lint: doc_comment_on_private_member
  /// Builds an empty one.
  Docs._empty();

  int get hidden => _hidden + _retries;

  Docs copy() => Docs._empty();
}

// expect_lint: doc_comment_on_private_member
/// A private class.
class _PrivateDocs {}

/// A public class with a plain description.
class PublicDocs {
  final _PrivateDocs inner = _PrivateDocs();
}
