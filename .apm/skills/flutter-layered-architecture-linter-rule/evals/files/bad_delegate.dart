import 'package:flutter_layered_architecture_annotations/flutter_layered_architecture_annotations.dart';
import 'package:meta/meta.dart';

@internal
@delegate
final class BadDelegate {
  const BadDelegate();

  /// public な入口が execute 以外 → delegate_execute_method
  Future<void> run() async {}
}
