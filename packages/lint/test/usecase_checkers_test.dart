import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:flutter_layered_architecture_lint/src/ast_compat.dart';
import 'package:flutter_layered_architecture_lint/src/usecase/usecase_checkers.dart';
import 'package:test/test.dart';

void main() {
  group('hasVisibleForTestingAnnotation', () {
    test('@visibleForTesting on method', () {
      final unit = parseString(
        content: '''
import 'package:meta/meta.dart';

class Sample {
  @visibleForTesting
  void helper() {}
}
''',
      ).unit;
      final method = methodNamed(classDeclarationOf(unit), 'helper');
      expect(hasVisibleForTestingAnnotation(method), isTrue);
    });

    test('@VisibleForTesting() on method', () {
      final unit = parseString(
        content: '''
import 'package:meta/meta.dart';

class Sample {
  @VisibleForTesting()
  void helper() {}
}
''',
      ).unit;
      final method = methodNamed(classDeclarationOf(unit), 'helper');
      expect(hasVisibleForTestingAnnotation(method), isTrue);
    });

    test('no annotation', () {
      final unit = parseString(
        content: '''
class Sample {
  void helper() {}
}
''',
      ).unit;
      final method = methodNamed(classDeclarationOf(unit), 'helper');
      expect(hasVisibleForTestingAnnotation(method), isFalse);
    });
  });

  group('productionInstanceMethodsOf', () {
    test('excludes @visibleForTesting; execute alone remains', () {
      final unit = parseString(
        content: '''
import 'package:meta/meta.dart';

class Sample {
  Future<void> execute() async {}

  @visibleForTesting
  void helper() {}
}
''',
      ).unit;
      final methods = productionInstanceMethodsOf(
        classDeclarationOf(unit),
      ).toList(growable: false);
      expect(methods, hasLength(1));
      expect(methods.single.name.lexeme, 'execute');
    });

    test('counts second production method', () {
      final unit = parseString(
        content: '''
class Sample {
  Future<void> execute() async {}

  void other() {}
}
''',
      ).unit;
      final methods = productionInstanceMethodsOf(
        classDeclarationOf(unit),
      ).toList(growable: false);
      expect(methods, hasLength(2));
    });
  });

  group('productionPublicInstanceMethodsOf', () {
    test('excludes @visibleForTesting; one public remains', () {
      final unit = parseString(
        content: '''
import 'package:meta/meta.dart';

class Sample {
  Future<Todo> execute(Request request) async => throw UnimplementedError();

  @visibleForTesting
  Future<void> debugReset() async {}

  void _private() {}
}
''',
      ).unit;
      final methods = productionPublicInstanceMethodsOf(
        classDeclarationOf(unit),
      ).toList(growable: false);
      expect(methods, hasLength(1));
      expect(methods.single.name.lexeme, 'execute');
    });

    test('counts second public method without annotation', () {
      final unit = parseString(
        content: '''
class Sample {
  Future<Todo> execute(Request request) async => throw UnimplementedError();

  Future<void> other(Request request) async {}
}
''',
      ).unit;
      final methods = productionPublicInstanceMethodsOf(
        classDeclarationOf(unit),
      ).toList(growable: false);
      expect(methods, hasLength(2));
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

MethodDeclaration methodNamed(ClassDeclaration node, String name) {
  for (final member in classDeclarationMembers(node)) {
    if (member is MethodDeclaration && member.name.lexeme == name) {
      return member;
    }
  }
  throw StateError('No method named $name');
}
