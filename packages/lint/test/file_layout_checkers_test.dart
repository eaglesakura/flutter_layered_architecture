import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:flutter_layered_architecture_lint/src/file_layout/file_layout_checkers.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  group('pascalToSnakeCase', () {
    test('converts AddTodoUsecase', () {
      expect(pascalToSnakeCase('AddTodoUsecase'), 'add_todo_usecase');
    });
    test('converts single segment Todo', () {
      expect(pascalToSnakeCase('Todo'), 'todo');
    });
    test('converts consecutive capitals HTTPClient', () {
      expect(pascalToSnakeCase('HTTPClient'), 'http_client');
    });
  });

  group('pascalCaseSegments', () {
    test('splits AddTodoUseCase', () {
      final segments = pascalCaseSegments('AddTodoUseCase');
      expect(segments.length, 4);
      expect(segments[0], 'Add');
      expect(segments[1], 'Todo');
      expect(segments[2], 'Use');
      expect(segments[3], 'Case');
    });

    test('keeps Usecase as one segment', () {
      final segments = pascalCaseSegments('AddTodoUsecase');
      expect(segments.length, 3);
      expect(segments[0], 'Add');
      expect(segments[1], 'Todo');
      expect(segments[2], 'Usecase');
    });

    test('splits HTTPClient', () {
      final segments = pascalCaseSegments('HTTPClient');
      expect(segments.length, 2);
      expect(segments[0], 'HTTP');
      expect(segments[1], 'Client');
    });
  });

  group('expectedFileNameForType', () {
    test('appends .dart to snake_case name', () {
      expect(
        expectedFileNameForType('AddTodoRequest'),
        'add_todo_request.dart',
      );
    });
  });

  group('expectedFileNameForType with keywords', () {
    const useCaseKeyword = FileNameKeyword(
      keySegments: ['Use', 'Case'],
      replacement: 'usecase',
    );
    const viewModelKeyword = FileNameKeyword(
      keySegments: ['View', 'Model'],
      replacement: 'viewmodel',
    );

    test('empty keywords AddTodoUseCase', () {
      expect(
        expectedFileNameForType('AddTodoUseCase'),
        'add_todo_use_case.dart',
      );
    });

    test('UseCase maps to usecase', () {
      expect(
        expectedFileNameForType(
          'AddTodoUseCase',
          keywords: [useCaseKeyword],
        ),
        'add_todo_usecase.dart',
      );
    });

    test('ViewModel maps to viewmodel', () {
      expect(
        expectedFileNameForType(
          'TodoListViewModel',
          keywords: [viewModelKeyword],
        ),
        'todo_list_viewmodel.dart',
      );
    });

    test('Usecase spelling does not match UseCase', () {
      expect(
        expectedFileNameForType(
          'AddTodoUsecase',
          keywords: [useCaseKeyword],
        ),
        'add_todo_usecase.dart',
      );
    });

    test('non-matching AddTodoRequest', () {
      expect(
        expectedFileNameForType(
          'AddTodoRequest',
          keywords: [useCaseKeyword],
        ),
        'add_todo_request.dart',
      );
    });

    test('keyword at start', () {
      expect(
        expectedFileNameForType('UseCase', keywords: [useCaseKeyword]),
        'usecase.dart',
      );
    });

    test('keyword at end', () {
      expect(
        expectedFileNameForType('FooUseCase', keywords: [useCaseKeyword]),
        'foo_usecase.dart',
      );
    });

    test('keyword then suffix', () {
      expect(
        expectedFileNameForType('UseCaseFoo', keywords: [useCaseKeyword]),
        'usecase_foo.dart',
      );
    });

    test('same keyword twice', () {
      expect(
        expectedFileNameForType(
          'UseCaseFooUseCase',
          keywords: [useCaseKeyword],
        ),
        'usecase_foo_usecase.dart',
      );
    });

    test('two keywords', () {
      expect(
        expectedFileNameForType(
          'AddTodoUseCaseViewModel',
          keywords: [useCaseKeyword, viewModelKeyword],
        ),
        'add_todo_usecase_viewmodel.dart',
      );
    });

    test('declaration order Case first', () {
      const caseKeyword = FileNameKeyword(
        keySegments: ['Case'],
        replacement: 'case',
      );
      expect(
        expectedFileNameForType(
          'AddTodoUseCase',
          keywords: [caseKeyword, useCaseKeyword],
        ),
        'add_todo_use_case.dart',
      );
    });

    test('replacement with underscore', () {
      const underscoreKeyword = FileNameKeyword(
        keySegments: ['Use', 'Case'],
        replacement: 'use_case',
      );
      expect(
        expectedFileNameForType(
          'AddTodoUseCase',
          keywords: [underscoreKeyword],
        ),
        'add_todo_use_case.dart',
      );
    });

    test('HTTPClient without keywords', () {
      expect(
        expectedFileNameForType('HTTPClient'),
        'http_client.dart',
      );
    });
  });

  group('parsePublicTypeFileNameKeywords', () {
    test('parses two keywords in order', () {
      const yamlText = '''
rules:
  public_type_file_name:
    keywords:
      UseCase: usecase
      ViewModel: viewmodel
''';
      final keywords = parsePublicTypeFileNameKeywords(yamlText);
      expect(keywords.length, 2);
      expect(keywords[0].keySegments.length, 2);
      expect(keywords[0].keySegments[0], 'Use');
      expect(keywords[0].keySegments[1], 'Case');
      expect(keywords[0].replacement, 'usecase');
      expect(keywords[1].keySegments.length, 2);
      expect(keywords[1].keySegments[0], 'View');
      expect(keywords[1].keySegments[1], 'Model');
      expect(keywords[1].replacement, 'viewmodel');
    });

    test('missing rules yields empty', () {
      expect(parsePublicTypeFileNameKeywords('layers: []').length, 0);
    });

    test('empty rules map yields empty', () {
      expect(parsePublicTypeFileNameKeywords('rules: {}').length, 0);
    });

    test('empty rule config yields empty', () {
      expect(
        parsePublicTypeFileNameKeywords('''
rules:
  public_type_file_name: {}
''').length,
        0,
      );
    });

    test('empty keywords map yields empty', () {
      expect(
        parsePublicTypeFileNameKeywords('''
rules:
  public_type_file_name:
    keywords: {}
''').length,
        0,
      );
    });

    test('invalid yaml yields empty', () {
      expect(parsePublicTypeFileNameKeywords('rules: [').length, 0);
    });

    test('skips empty string value', () {
      expect(
        parsePublicTypeFileNameKeywords('''
rules:
  public_type_file_name:
    keywords:
      UseCase: ""
''').length,
        0,
      );
    });
  });

  group('resolveFileNameKeywordsForPath', () {
    test('missing yaml yields empty', () {
      final tempDir = Directory.systemTemp.createTempSync('file_layout_kw_');
      try {
        final packageRoot = p.join(tempDir.path, 'my_pkg');
        Directory(p.join(packageRoot, 'lib')).createSync(recursive: true);
        File(p.join(packageRoot, 'pubspec.yaml'))
            .writeAsStringSync('name: my_pkg\n');
        final dartFile = p.join(packageRoot, 'lib', 'x.dart');
        File(dartFile).writeAsStringSync('void main() {}');
        expect(resolveFileNameKeywordsForPath(dartFile).length, 0);
      } finally {
        tempDir.deleteSync(recursive: true);
      }
    });

    test('reads keywords from layered_architecture.yaml', () {
      final tempDir = Directory.systemTemp.createTempSync('file_layout_kw_');
      try {
        final packageRoot = p.join(tempDir.path, 'my_pkg');
        Directory(p.join(packageRoot, 'lib')).createSync(recursive: true);
        File(p.join(packageRoot, 'pubspec.yaml'))
            .writeAsStringSync('name: my_pkg\n');
        File(p.join(packageRoot, 'layered_architecture.yaml'))
            .writeAsStringSync(
              '''
rules:
  public_type_file_name:
    keywords:
      UseCase: usecase
      ViewModel: viewmodel
''',
            );
        final dartFile = p.join(packageRoot, 'lib', 'x.dart');
        File(dartFile).writeAsStringSync('void main() {}');
        final keywords = resolveFileNameKeywordsForPath(dartFile);
        expect(keywords.length, 2);
        expect(keywords[0].keySegments.length, 2);
        expect(keywords[0].keySegments[0], 'Use');
        expect(keywords[0].keySegments[1], 'Case');
        expect(keywords[0].replacement, 'usecase');
        expect(keywords[1].keySegments.length, 2);
        expect(keywords[1].keySegments[0], 'View');
        expect(keywords[1].keySegments[1], 'Model');
        expect(keywords[1].replacement, 'viewmodel');
      } finally {
        tempDir.deleteSync(recursive: true);
      }
    });
  });

  group('packageRelativePosixPath', () {
    test('returns relative path under package root', () {
      expect(
        packageRelativePosixPath(
          packageRoot: '/Users/me/work/app_packages/usecase/todo',
          filePath: '/Users/me/work/app_packages/usecase/todo/lib/src/foo.dart',
        ),
        'lib/src/foo.dart',
      );
    });

    test('returns empty string for package root itself', () {
      expect(
        packageRelativePosixPath(
          packageRoot: '/pkg',
          filePath: '/pkg',
        ),
        '',
      );
    });

    test('returns null for path outside package root', () {
      expect(
        packageRelativePosixPath(
          packageRoot: '/pkg',
          filePath: '/other/lib/src/foo.dart',
        ),
        isNull,
      );
    });

    test('normalizes Windows separators', () {
      expect(
        packageRelativePosixPath(
          packageRoot: r'C:\Users\me\repo\packages\pkg',
          filePath: r'C:\Users\me\repo\packages\pkg\lib\src\foo.dart',
        ),
        'lib/src/foo.dart',
      );
    });
  });

  group('isPackageRelativeUnderTopDir OS examples', () {
    const macRoot = '/Users/me/work/app_packages/usecase/todo';
    const linuxRoot = '/home/runner/work/repo/packages/pkg';
    const linuxCiRoot =
        '/var/lib/selfhosted-runners/godzenon/pocket_kosodate-4/'
        '_work/pocket_kosodate/pocket_kosodate/app_packages/data/'
        'repository/authentication/_impl';
    const windowsRoot = r'C:\Users\me\repo\packages\pkg';

    test('macOS lib and test paths', () {
      expect(
        isPackageRelativeUnderTopDir(
          packageRoot: macRoot,
          filePath: '$macRoot/lib/src/foo.dart',
          topDir: 'lib',
        ),
        isTrue,
      );
      expect(
        isPackageRelativeUnderTopDir(
          packageRoot: macRoot,
          filePath: '$macRoot/lib/src/foo.dart',
          topDir: 'test',
        ),
        isFalse,
      );
      expect(
        isPackageRelativeUnderTopDir(
          packageRoot: macRoot,
          filePath: '$macRoot/test/foo_test.dart',
          topDir: 'lib',
        ),
        isFalse,
      );
      expect(
        isPackageRelativeUnderTopDir(
          packageRoot: macRoot,
          filePath: '$macRoot/test/foo_test.dart',
          topDir: 'test',
        ),
        isTrue,
      );
    });

    test('Linux lib and test paths', () {
      expect(
        isPackageRelativeUnderTopDir(
          packageRoot: linuxRoot,
          filePath: '$linuxRoot/lib/src/foo.dart',
          topDir: 'lib',
        ),
        isTrue,
      );
      expect(
        isPackageRelativeUnderTopDir(
          packageRoot: linuxRoot,
          filePath: '$linuxRoot/test/foo_test.dart',
          topDir: 'lib',
        ),
        isFalse,
      );
      expect(
        isPackageRelativeUnderTopDir(
          packageRoot: linuxRoot,
          filePath: '$linuxRoot/test/foo_test.dart',
          topDir: 'test',
        ),
        isTrue,
      );
    });

    test('Linux CI /var/lib does not treat test as lib', () {
      expect(
        isPackageRelativeUnderTopDir(
          packageRoot: linuxCiRoot,
          filePath: '$linuxCiRoot/test/sign_out_delegate_test.dart',
          topDir: 'lib',
        ),
        isFalse,
      );
      expect(
        isPackageRelativeUnderTopDir(
          packageRoot: linuxCiRoot,
          filePath: '$linuxCiRoot/test/sign_out_delegate_test.dart',
          topDir: 'test',
        ),
        isTrue,
      );
      expect(
        isPackageRelativeUnderTopDir(
          packageRoot: linuxCiRoot,
          filePath: '$linuxCiRoot/lib/src/sign_out_delegate.dart',
          topDir: 'lib',
        ),
        isTrue,
      );
      expect(
        isPackageRelativeUnderTopDir(
          packageRoot: linuxCiRoot,
          filePath: '$linuxCiRoot/lib/src/sign_out_delegate.dart',
          topDir: 'test',
        ),
        isFalse,
      );
    });

    test('Windows lib and test paths with backslash separators', () {
      expect(
        isPackageRelativeUnderTopDir(
          packageRoot: windowsRoot,
          filePath: r'C:\Users\me\repo\packages\pkg\lib\src\foo.dart',
          topDir: 'lib',
        ),
        isTrue,
      );
      expect(
        isPackageRelativeUnderTopDir(
          packageRoot: windowsRoot,
          filePath: r'C:\Users\me\repo\packages\pkg\test\foo_test.dart',
          topDir: 'lib',
        ),
        isFalse,
      );
      expect(
        isPackageRelativeUnderTopDir(
          packageRoot: windowsRoot,
          filePath: r'C:\Users\me\repo\packages\pkg\test\foo_test.dart',
          topDir: 'test',
        ),
        isTrue,
      );
    });

    test('boundary cases', () {
      expect(
        isPackageRelativeUnderTopDir(
          packageRoot: macRoot,
          filePath: '/Users/me/work/other/lib/src/foo.dart',
          topDir: 'lib',
        ),
        isFalse,
      );
      expect(
        isPackageRelativeUnderTopDir(
          packageRoot: macRoot,
          filePath: '$macRoot/lib/foo.dart',
          topDir: 'lib',
        ),
        isTrue,
      );
      expect(
        isPackageRelativeUnderTopDir(
          packageRoot: macRoot,
          filePath: '$macRoot/library/src/foo.dart',
          topDir: 'lib',
        ),
        isFalse,
      );
      expect(
        isPackageRelativeUnderTopDir(
          packageRoot: macRoot,
          filePath: macRoot,
          topDir: 'lib',
        ),
        isFalse,
      );
    });
  });

  group('isUnderTestDirectory / isUnderLibDirectory with pubspec', () {
    test('classifies lib and test under real package root', () {
      final tempDir = Directory.systemTemp.createTempSync('file_layout_dir_');
      try {
        final packageRoot = p.join(tempDir.path, 'my_pkg');
        Directory(p.join(packageRoot, 'lib', 'src'))
            .createSync(recursive: true);
        Directory(p.join(packageRoot, 'test')).createSync(recursive: true);
        File(p.join(packageRoot, 'pubspec.yaml'))
            .writeAsStringSync('name: my_pkg\n');
        final libFile = p.join(packageRoot, 'lib', 'src', 'foo.dart');
        final testFile = p.join(packageRoot, 'test', 'foo_test.dart');
        File(libFile).writeAsStringSync('void main() {}');
        File(testFile).writeAsStringSync('void main() {}');

        expect(isUnderLibDirectory(libFile), isTrue);
        expect(isUnderTestDirectory(libFile), isFalse);
        expect(isUnderLibDirectory(testFile), isFalse);
        expect(isUnderTestDirectory(testFile), isTrue);
      } finally {
        tempDir.deleteSync(recursive: true);
      }
    });

    test('returns false when pubspec.yaml is missing', () {
      final tempDir = Directory.systemTemp.createTempSync('file_layout_nopub_');
      try {
        final orphanLib = p.join(tempDir.path, 'lib', 'src', 'foo.dart');
        Directory(p.dirname(orphanLib)).createSync(recursive: true);
        File(orphanLib).writeAsStringSync('void main() {}');
        expect(isUnderLibDirectory(orphanLib), isFalse);
        expect(isUnderTestDirectory(orphanLib), isFalse);
      } finally {
        tempDir.deleteSync(recursive: true);
      }
    });
  });

  group('publicNamedTypesOf', () {
    test('flags Request+Usecase co-location as two public types', () {
      final unit = parseString(
        content: '''
final class AddTodoRequest {
  const AddTodoRequest();
}

abstract interface class AddTodoUsecase {
  const AddTodoUsecase();
}
''',
      ).unit;

      final types = publicNamedTypesOf(unit).toList(growable: false);
      expect(types.length, 2);
      expect(types[0].name.lexeme, 'AddTodoRequest');
      expect(types[1].name.lexeme, 'AddTodoUsecase');
      // Splitting is required: one_public_type_per_file would fire on 2nd+.
      expect(types.length >= 2, isTrue);
    });

    test('allows one public type with private helpers', () {
      final unit = parseString(
        content: '''
final class Foo {
  const Foo();
}

final class _Helper {
  const _Helper();
}

final class _Another {
  const _Another();
}
''',
      ).unit;
      expect(publicNamedTypesOf(unit).length, 1);
    });

    test('allows zero public types', () {
      final unit = parseString(
        content: '''
final class _OnlyPrivate {
  const _OnlyPrivate();
}

void topLevel() {}
''',
      ).unit;
      expect(publicNamedTypesOf(unit).length, 0);
    });

    test('ignores typedef', () {
      final unit = parseString(
        content: '''
typedef Callback = void Function();
typedef IntList = List<int>;
''',
      ).unit;
      expect(publicNamedTypesOf(unit).length, 0);
    });

    test('counts named extension as one public type', () {
      final unit = parseString(
        content: '''
extension StringX on String {
  String get doubled => this + this;
}
''',
      ).unit;
      final types = publicNamedTypesOf(unit).toList(growable: false);
      expect(types.length, 1);
      expect(types.single.name.lexeme, 'StringX');
    });

    test('ignores unnamed extension', () {
      final unit = parseString(
        content: '''
extension on String {
  String get doubled => this + this;
}
''',
      ).unit;
      expect(publicNamedTypesOf(unit).length, 0);
    });
  });

  group('file name match helpers', () {
    test('matching basename for single public type', () {
      final unit = parseString(
        content: '''
final class AddTodoUsecase {
  const AddTodoUsecase();
}
''',
      ).unit;
      final types = publicNamedTypesOf(unit).toList(growable: false);
      expect(types.length, 1);
      expect(
        expectedFileNameForType(types.single.name.lexeme),
        'add_todo_usecase.dart',
      );
      expect(
        fileBasename('/pkg/lib/src/add_todo_usecase.dart'),
        expectedFileNameForType(types.single.name.lexeme),
      );
    });

    test('mismatching basename is detectable', () {
      final unit = parseString(
        content: '''
final class AddTodoRequest {
  const AddTodoRequest();
}
''',
      ).unit;
      final types = publicNamedTypesOf(unit).toList(growable: false);
      expect(types.length, 1);
      expect(
        fileBasename('/pkg/lib/src/add_todo_usecase.dart') !=
            expectedFileNameForType(types.single.name.lexeme),
        isTrue,
      );
    });
  });

  group('hasPartOfDirective', () {
    test('detects part of', () {
      final unit = parseString(
        content: '''
part of 'library.dart';

final class Generated {
  const Generated();
}
''',
      ).unit;
      expect(hasPartOfDirective(unit), isTrue);
    });

    test('returns false for normal library files', () {
      final unit = parseString(
        content: '''
final class Foo {
  const Foo();
}
''',
      ).unit;
      expect(hasPartOfDirective(unit), isFalse);
    });
  });
}
