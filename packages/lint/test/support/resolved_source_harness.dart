import 'dart:io';

import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:path/path.dart' as p;

/// 解決済み AST を得るためのテストハーネス（1 グループで 1 つ共有する）.
final class ResolvedSourceHarness {
  ResolvedSourceHarness._(this.root, this._collection);

  /// 一時ディレクトリのルート（symlink 解決・正規化済み）.
  final String root;
  final AnalysisContextCollection _collection;
  var _counter = 0;

  /// 一時ディレクトリを作りハーネスを生成する.
  static ResolvedSourceHarness create() {
    final root = p.normalize(
      Directory.systemTemp
          .createTempSync('switch_type_match_test_')
          .resolveSymbolicLinksSync(),
    );
    File(p.join(root, 'pubspec.yaml')).writeAsStringSync(
      'name: sample\nenvironment:\n  sdk: ">=3.14.0 <4.0.0"\n',
    );
    return ResolvedSourceHarness._(
      root,
      AnalysisContextCollection(includedPaths: [root]),
    );
  }

  /// [content] を `lib/` 配下（または [relativePath]）へ書き、解決済み結果を返す.
  Future<ResolvedUnitResult> resolve(
    String content, {
    String? relativePath,
  }) async {
    _counter++;
    final path = p.join(root, relativePath ?? 'lib/case_$_counter.dart');
    File(path)
      ..createSync(recursive: true)
      ..writeAsStringSync(content);
    final context = _collection.contextFor(path);
    context.changeFile(path);
    await context.applyPendingFileChanges();
    final result = await context.currentSession.getResolvedUnit(path);
    if (result is! ResolvedUnitResult) {
      throw StateError('Failed to resolve $path: $result');
    }
    return result;
  }

  /// コンテキストの解放と一時ディレクトリの削除を行う.
  Future<void> dispose() async {
    await _collection.dispose();
    Directory(root).deleteSync(recursive: true);
  }
}
