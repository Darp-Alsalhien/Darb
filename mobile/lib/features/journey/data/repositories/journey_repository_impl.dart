import '../../../../core/error/failure.dart';
import '../../domain/entities/encouragement.dart';
import '../../domain/entities/journey.dart';
import '../../domain/entities/leaderboard.dart';
import '../../domain/entities/path_world.dart';
import '../../domain/repositories/journey_repository.dart';
import '../datasources/journey_remote_datasource.dart';
import '../dto/journey_dto.dart';

final class JourneyRepositoryImpl implements JourneyRepository {
  JourneyRepositoryImpl(this._remote);

  final JourneyRemoteDatasource _remote;

  @override
  Future<Journey> journey(String studentId) =>
      _guard(() async => journeyFromJson(await _remote.journey(studentId)));

  @override
  Future<void> chooseWorld(PathWorld world) =>
      _guard(() => _remote.chooseWorld(world.apiValue));

  @override
  Future<Leaderboard> leaderboard(String circleId, {String? studentId}) =>
      _guard(
        () async => leaderboardFromJson(
          await _remote.leaderboard(circleId, studentId: studentId),
        ),
      );

  @override
  Future<List<Encouragement>> encouragements(String studentId) =>
      _guard(() async {
        final rows = await _remote.encouragements(studentId);
        return rows
            .map(encouragementFromJson)
            .whereType<Encouragement>()
            .toList(growable: false);
      });

  @override
  Future<Encouragement> sendEncouragement(
    String studentId,
    EncouragementCode code,
  ) => _guard(() async {
    final sent = encouragementFromJson(
      await _remote.sendEncouragement(studentId, code.apiValue),
    );
    if (sent == null) throw const ServerFailure('Unexpected response');
    return sent;
  });

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on Failure {
      rethrow;
    } catch (e) {
      throw UnexpectedFailure(e.toString());
    }
  }
}
