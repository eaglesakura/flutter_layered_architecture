import 'package:analyzer/dart/ast/syntactic_entity.dart';
import 'package:flutter_layered_architecture_lint/src/switch_type_match/switch_type_match_violation_kind.dart';
import 'package:meta/meta.dart';

/// `switch_type_match` の違反 1 件（種別と報告位置）.
@internal
final class SwitchTypeMatchViolation {
  /// [SwitchTypeMatchViolation] を生成する.
  const SwitchTypeMatchViolation({
    required this.kind,
    required this.target,
  });

  /// 違反種別.
  final SwitchTypeMatchViolationKind kind;

  /// 報告位置.
  final SyntacticEntity target;
}
