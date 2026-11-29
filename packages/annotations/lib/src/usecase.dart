/// `@usecase` 記法用の定数インスタンス.
///
/// Example:
/// ```dart
/// @usecase
/// abstract interface class ListTodosUsecase {
///   const ListTodosUsecase();
///
///   Future<List<Todo>> execute(ListTodosRequest request);
/// }
/// ```
const usecase = Usecase();

/// Flutter Layered Architecture における Usecase 型を示すアノテーション.
///
/// Usecase の interface に付与し、
/// `flutter_layered_architecture_lint` が構造を検証できるようにする.
/// 実装への再付与は任意。`extends` / `implements` / `with` で辿れる
/// スーパータイプに本アノテーションがあれば、実装型にも同じ制約が適用される
/// （適用ファイルはパッケージの `lib/` 配下のみ）.
///
/// NOTE.
/// public インスタンスメソッドは1つまでとする（2つ以上は WARNING）.
///
/// Example:
/// ```dart
/// @usecase
/// abstract interface class ListTodosUsecase {
///   const ListTodosUsecase();
///
///   Future<List<Todo>> execute(ListTodosRequest request);
/// }
/// ```
final class Usecase {
  /// [Usecase] アノテーションを生成する.
  ///
  /// Example:
  /// ```dart
  /// const annotation = Usecase();
  /// ```
  const Usecase();
}
