import '../entities/memorization_session.dart';

abstract interface class MemorizationRepository {
  Future<void> create({required MemorizationCreateInput input});

  Future<void> update({
    required String id,
    required MemorizationUpdateInput input,
  });
}
