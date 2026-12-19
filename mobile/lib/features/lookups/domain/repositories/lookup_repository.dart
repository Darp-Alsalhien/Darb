import '../entities/lookup_option.dart';

abstract interface class LookupRepository {
  Future<List<LookupOption>> students({String? mosqueId});

  Future<List<LookupOption>> myChildren();

  Future<List<LookupOption>> teachers({String? mosqueId});

  Future<List<LookupOption>> circles({String? mosqueId});

  Future<List<LookupOption>> enrollments({
    String? circleId,
    String? studentId,
    String? mosqueId,
  });

  Future<List<LookupOption>> mosques();

  Future<List<LookupOption>> searchUsers(String query);

  Future<List<LookupOption>> parentStudents();
}
