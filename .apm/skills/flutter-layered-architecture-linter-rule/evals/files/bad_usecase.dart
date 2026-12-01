import 'package:flutter_layered_architecture_annotations/flutter_layered_architecture_annotations.dart';

@usecase
abstract interface class BadUsecase {
  Future<void> doA();
  Future<void> doB();
}
