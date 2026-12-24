import '../../../core/error/failure.dart';
import '../domain/repositories/onboarding_repository.dart';
import 'onboarding_remote_datasource.dart';

final class OnboardingRepositoryImpl implements OnboardingRepository {
  OnboardingRepositoryImpl(this._remote);

  final OnboardingRemoteDatasource _remote;

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on Failure {
      rethrow;
    } catch (e) {
      throw UnexpectedFailure(e.toString());
    }
  }

  @override
  Future<Map<String, dynamic>> onboardMosque(Map<String, dynamic> body) =>
      _guard(() => _remote.onboardMosque(body));

  @override
  Future<Map<String, dynamic>> previewAdminJoin(String code) =>
      _guard(() => _remote.previewAdminJoin(code));

  @override
  Future<Map<String, dynamic>> joinMosqueAsAdmin(String inviteCode) =>
      _guard(() => _remote.joinMosqueAsAdmin(inviteCode));

  @override
  Future<List<Map<String, dynamic>>> searchMosques({
    String? q,
    String? country,
    String? city,
  }) =>
      _guard(() => _remote.searchMosques(q: q, country: country, city: city));

  @override
  Future<Map<String, dynamic>> requestJoin(String mosqueId) =>
      _guard(() => _remote.requestJoin(mosqueId));

  @override
  Future<void> cancelJoinRequest() => _guard(_remote.cancelJoinRequest);
}
