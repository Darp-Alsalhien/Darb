import '../entities/encouragement.dart';
import '../entities/journey.dart';
import '../entities/leaderboard.dart';
import '../entities/path_world.dart';

/// Every method throws a [Failure] subtype on error.
abstract interface class JourneyRepository {
  Future<Journey> journey(String studentId);

  /// The signed-in student chooses the scenery of their own path.
  Future<void> chooseWorld(PathWorld world);

  /// Parents pass [studentId] so their child is returned as `me`.
  Future<Leaderboard> leaderboard(String circleId, {String? studentId});

  /// Newest first, at most 20.
  Future<List<Encouragement>> encouragements(String studentId);

  /// Parent of [studentId] only; at most five per day.
  Future<Encouragement> sendEncouragement(
    String studentId,
    EncouragementCode code,
  );
}
