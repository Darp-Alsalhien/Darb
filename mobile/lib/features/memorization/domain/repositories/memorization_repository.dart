import '../entities/memorization_session.dart';

abstract interface class MemorizationRepository {
  Future<void> create({required MemorizationCreateInput input});

  /// The signed-in student logs their own recitation, without a grade.
  Future<void> createOwn({required MemorizationCreateInput input});

  Future<void> update({
    required String id,
    required MemorizationUpdateInput input,
  });
}
