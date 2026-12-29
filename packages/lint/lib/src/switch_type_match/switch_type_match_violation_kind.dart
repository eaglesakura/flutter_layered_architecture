import 'package:meta/meta.dart';

/// `switch_type_match` の違反種別.
@internal
enum SwitchTypeMatchViolationKind {
  /// `switch` の `default:`.
  defaultClause('do not use `default:`; list every case'),

  /// `switch` のトップレベル catch-all パターン（`_` / 全捕捉 / 変数束縛）.
  catchAllPattern('do not use a catch-all pattern; list every case'),

  /// `==` / `!=` による比較.
  equalityComparison('do not compare with `==` / `!=`; use switch'),

  /// `is` / `is!` による型判定.
  typeTest('do not test with `is` / `is!`; use switch'),

  /// `if-case` による分岐.
  ifCase('do not branch with if-case; use switch');

  const SwitchTypeMatchViolationKind(this.message);

  /// 診断メッセージの本文.
  final String message;
}
