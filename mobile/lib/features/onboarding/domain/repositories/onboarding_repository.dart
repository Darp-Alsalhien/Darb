abstract interface class OnboardingRepository {
  Future<Map<String, dynamic>> onboardMosque(Map<String, dynamic> body);

  Future<Map<String, dynamic>> previewAdminJoin(String code);

  Future<Map<String, dynamic>> joinMosqueAsAdmin(String inviteCode);

  Future<List<Map<String, dynamic>>> searchMosques({
    String? q,
    String? country,
    String? city,
  });

  Future<Map<String, dynamic>> requestJoin(String mosqueId);

  Future<void> cancelJoinRequest();
}
