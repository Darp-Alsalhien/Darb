import '../entities/circle_create_input.dart';

abstract interface class CircleRepository {
  Future<void> create({required CircleCreateInput input});
}
