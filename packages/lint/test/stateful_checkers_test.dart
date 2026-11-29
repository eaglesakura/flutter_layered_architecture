import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:flutter_layered_architecture_lint/src/stateful/stateful_checkers.dart';
import 'package:test/test.dart';

void main() {
  const annotationsImport =
      "import 'package:flutter_layered_architecture_annotations/"
      "flutter_layered_architecture_annotations.dart';";

  group('statefulRuleAnnotationLabel', () {
    test('@viewModel only', () {
      final unit = parseString(
        content:
            '''
$annotationsImport

@viewModel
class V {}
''',
      ).unit;
      expect(
        statefulRuleAnnotationLabel(classDeclarationOf(unit)),
        '@viewModel',
      );
    });

    test('@stateful only', () {
      final unit = parseString(
        content:
            '''
$annotationsImport

@stateful
class S {}
''',
      ).unit;
      expect(
        statefulRuleAnnotationLabel(classDeclarationOf(unit)),
        '@stateful',
      );
    });

    test('@stateful and @viewModel', () {
      final unit = parseString(
        content:
            '''
$annotationsImport

@stateful
@viewModel
class Both {}
''',
      ).unit;
      expect(
        statefulRuleAnnotationLabel(classDeclarationOf(unit)),
        '@stateful/@viewModel',
      );
    });
  });
}

ClassDeclaration classDeclarationOf(CompilationUnit unit) {
  for (final declaration in unit.declarations) {
    if (declaration is ClassDeclaration) {
      return declaration;
    }
  }
  throw StateError('No class declaration in unit');
}
