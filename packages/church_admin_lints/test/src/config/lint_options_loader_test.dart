import 'package:analyzer/file_system/memory_file_system.dart';
import 'package:church_admin_lints/src/config/lint_options_loader.dart';
import 'package:test/test.dart';

void main() {
  group('LintOptionsLoader', () {
    late MemoryResourceProvider files;
    late LintOptionsLoader loader;

    setUp(() {
      files = MemoryResourceProvider();
      loader = LintOptionsLoader(files);
      files.newFile('/repo/shared.yaml', '''
church_admin_lints:
  rule_a: true
  rule_b: true
''');
    });

    test('reads rules from the file the package options include', () {
      files
        ..newFile('/repo/pkg/pubspec.yaml', '')
        ..newFile('/repo/pkg/analysis_options.yaml', 'include: ../shared.yaml');

      expect(
        loader.ruleOptionsFor('/repo/pkg/lib/a.dart', 'rule_a').isEnabled,
        isTrue,
      );
    });

    test('lets the including file override an included rule', () {
      files
        ..newFile('/repo/pkg/pubspec.yaml', '')
        ..newFile('/repo/pkg/analysis_options.yaml', '''
include: ../shared.yaml
church_admin_lints:
  rule_b: false
''');

      expect(
        loader.ruleOptionsFor('/repo/pkg/lib/a.dart', 'rule_a').isEnabled,
        isTrue,
      );
      expect(
        loader.ruleOptionsFor('/repo/pkg/lib/a.dart', 'rule_b').isEnabled,
        isFalse,
      );
    });

    test('resolves paths from the package root for a nested options file', () {
      files
        ..newFile('/repo/pkg/pubspec.yaml', '')
        ..newFile('/repo/pkg/analysis_options.yaml', '''
church_admin_lints:
  rule_a: true
''')
        ..newFile(
          '/repo/pkg/test/analysis_options.yaml',
          'include: ../../shared.yaml',
        );

      final options = loader.ruleOptionsFor(
        '/repo/pkg/test/a_test.dart',
        'rule_a',
      );

      expect(options.rootDirectory, '/repo/pkg');
    });
  });
}
