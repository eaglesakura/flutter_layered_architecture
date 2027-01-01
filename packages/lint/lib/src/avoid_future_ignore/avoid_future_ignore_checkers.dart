import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/syntactic_entity.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:flutter_layered_architecture_lint/src/file_layout/file_layout_checkers.dart';
import 'package:meta/meta.dart';

/// `avoid_future_ignore` をスキップすべきファイルかを判定する.
///
/// `lib/` 配下でない、`part of` ファイル、または exclude 対象の
/// basename の場合は true.
/// `test/` は `lib/` 配下でないため true になる（`test/` への警告はしない）.
///
/// Example:
/// ```dart
/// shouldSkipAvoidFutureIgnoreLint(path: resolver.path, unit: unit);
/// ```
@internal
bool shouldSkipAvoidFutureIgnoreLint({
  required String path,
  required CompilationUnit unit,
}) {
  if (hasPartOfDirective(unit)) {
    return true;
  }
  if (_matchesExcludedBasename(path)) {
    return true;
  }
  return !isUnderLibDirectory(path);
}

/// [node] が `Future` の `.ignore()` 呼び出しかを判定する.
///
/// メソッド名が `ignore` で、解決済み element が `dart:async` の
/// `FutureExtensions.ignore`、または将来の SDK で `Future` 本体に
/// 移った `ignore` の `MethodElement` のときだけ true.
/// `Future.ignore()` は SDK の拡張（`FutureExtensions on Future<T>`）で
/// 定義されているため、所属が `ClassElement` と `ExtensionElement` の
/// どちらでも受け入れる.
/// 拡張の場合は定義元ライブラリと拡張名も確認し、利用者が `Future` に
/// 自作した `ignore()` 拡張は対象外とする.
/// 未解決の場合は false.
/// 静的型のみで判定しないため、同名メソッドを持つ独自型は対象外.
///
/// Example:
/// ```dart
/// isFutureIgnoreInvocation(invocation); // Future<int>.value(1).ignore() は true
/// ```
@internal
bool isFutureIgnoreInvocation(MethodInvocation node) {
  if (node.methodName.name != 'ignore') {
    return false;
  }
  final element = node.methodName.element;
  if (element is! MethodElement) {
    return false;
  }
  final enclosing = element.enclosingElement;
  if (enclosing is ClassElement) {
    return enclosing.name == 'Future' &&
        enclosing.library.uri.toString() == 'dart:async';
  }
  if (enclosing is ExtensionElement) {
    if (enclosing.name != 'FutureExtensions' ||
        enclosing.library.uri.toString() != 'dart:async') {
      return false;
    }
    final extended = enclosing.extendedType;
    if (extended is! InterfaceType) {
      return false;
    }
    return extended.element.name == 'Future' &&
        extended.element.library.uri.toString() == 'dart:async';
  }
  return false;
}

/// [unit] 内の `Future.ignore()` 呼び出しを列挙する.
///
/// 戻り値は報告ノード（メソッド名のトークン）.
/// 同一オフセットは重複しない.
///
/// Example:
/// ```dart
/// final targets = findAvoidFutureIgnoreViolations(unit);
/// ```
@internal
List<SyntacticEntity> findAvoidFutureIgnoreViolations(CompilationUnit unit) {
  final targets = <SyntacticEntity>[];
  unit.accept(_Finder(targets));
  return targets;
}

/// [path] の basename が exclude 対象（probe / `*.gen.dart`）かを判定する.
bool _matchesExcludedBasename(String path) {
  final name = fileBasename(path);
  if (name.endsWith('.gen.dart')) {
    return true;
  }
  if (name.endsWith('_lint_probe.dart')) {
    return true;
  }
  if (name.startsWith('probe_') && name.endsWith('.dart')) {
    return true;
  }
  return false;
}

/// `Future.ignore()` 呼び出しを収集する Visitor.
final class _Finder extends RecursiveAstVisitor<void> {
  _Finder(this.targets);

  /// 報告ノードの蓄積先.
  final List<SyntacticEntity> targets;

  /// 既に報告したオフセット（同一位置の二重報告を防ぐ）.
  final Set<int> reportedOffsets = <int>{};

  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (isFutureIgnoreInvocation(node) &&
        reportedOffsets.add(node.methodName.offset)) {
      targets.add(node.methodName);
    }
    super.visitMethodInvocation(node);
  }
}
