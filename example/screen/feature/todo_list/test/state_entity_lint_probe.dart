import 'package:flutter_layered_architecture_annotations/flutter_layered_architecture_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:meta/meta.dart';

part 'state_entity_lint_probe.freezed.dart';

/// `@state` / `@entity` 各診断の固定 probe（手書き declaration ファイル）.

// expect_lint: state_entity_freezed
@state
final class ProbeStateEntityNotFreezed {
  const ProbeStateEntityNotFreezed();
}

// expect_lint: state_entity_internal
@state
@freezed
abstract class ProbeStateEntityMissingInternal
    with _$ProbeStateEntityMissingInternal {
  const factory ProbeStateEntityMissingInternal({
    required int value,
  }) = _ProbeStateEntityMissingInternal;
}

// expect_lint: state_entity_exclusive
@internal
@state
@entity
@freezed
abstract class ProbeStateEntityBoth with _$ProbeStateEntityBoth {
  const factory ProbeStateEntityBoth({
    required int value,
  }) = _ProbeStateEntityBoth;
}

// expect_lint: state_entity_required_parameters
@internal
@state
@freezed
abstract class ProbeStateEntityDefaultParameter
    with _$ProbeStateEntityDefaultParameter {
  const factory ProbeStateEntityDefaultParameter({
    @Default(0) int value,
  }) = _ProbeStateEntityDefaultParameter;
}

// expect_lint: state_entity_required_parameters
@internal
@state
@freezed
abstract class ProbeStateEntityDartDefault with _$ProbeStateEntityDartDefault {
  const factory ProbeStateEntityDartDefault({
    int value = 0,
  }) = _ProbeStateEntityDartDefault;
}

// expect_lint: state_entity_no_named_factory
@internal
@state
@freezed
abstract class ProbeStateEntityNamedFactory
    with _$ProbeStateEntityNamedFactory {
  const factory ProbeStateEntityNamedFactory({
    required int value,
  }) = _ProbeStateEntityNamedFactory;

  factory ProbeStateEntityNamedFactory.zero() =>
      const ProbeStateEntityNamedFactory(value: 0);
}

/// Freezed sealed バリアント（redirecting named factory）は
/// `state_entity_no_named_factory` の対象外（正例・expect_lint なし）.
@internal
@state
@Freezed()
sealed class ProbeStateEntitySealedOk with _$ProbeStateEntitySealedOk {
  const factory ProbeStateEntitySealedOk.idle({
    required int value,
  }) = ProbeStateEntitySealedOkIdle;

  const factory ProbeStateEntitySealedOk.ready({
    required int value,
    required String label,
  }) = ProbeStateEntitySealedOkReady;
}

// expect_lint: state_entity_required_parameters
@internal
@state
@Freezed()
sealed class ProbeStateEntitySealedDefault
    with _$ProbeStateEntitySealedDefault {
  const factory ProbeStateEntitySealedDefault.idle({
    @Default(0) int value,
  }) = ProbeStateEntitySealedDefaultIdle;

  const factory ProbeStateEntitySealedDefault.ready({
    required int value,
  }) = ProbeStateEntitySealedDefaultReady;
}

// expect_lint: state_entity_no_named_factory
@internal
@state
@Freezed()
sealed class ProbeStateEntitySealedNamedFactory
    with _$ProbeStateEntitySealedNamedFactory {
  const factory ProbeStateEntitySealedNamedFactory.idle({
    required int value,
  }) = ProbeStateEntitySealedNamedFactoryIdle;

  factory ProbeStateEntitySealedNamedFactory.zero() =>
      const ProbeStateEntitySealedNamedFactory.idle(value: 0);
}
