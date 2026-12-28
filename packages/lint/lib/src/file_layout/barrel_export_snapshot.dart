import 'package:meta/meta.dart';

/// バレル公開面のスナップショット.
///
/// [hasBarrels] は `library;` 付きバレルが1つ以上あるか.
/// [exportedNames] は公開 export に現れる名前集合.
@internal
final class BarrelExportSnapshot {
  /// [BarrelExportSnapshot] を生成する.
  const BarrelExportSnapshot({
    required this.hasBarrels,
    required this.exportedNames,
  });

  /// `library;` 付きバレルが1つ以上あるか.
  final bool hasBarrels;

  /// 公開 export に現れる名前集合.
  final Set<String> exportedNames;
}
