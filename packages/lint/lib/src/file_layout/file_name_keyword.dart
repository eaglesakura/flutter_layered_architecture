import 'package:meta/meta.dart';

/// ファイル名キーワード（キーのセグメント列と置換文字列）.
@internal
final class FileNameKeyword {
  /// [FileNameKeyword] を生成する.
  const FileNameKeyword({
    required this.keySegments,
    required this.replacement,
  });

  /// PascalCase セグメント列.
  final List<String> keySegments;

  /// 置換後のピース（小文字化しない）.
  final String replacement;
}
