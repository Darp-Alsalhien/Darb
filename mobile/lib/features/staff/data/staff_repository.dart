import '../../../core/network/mutation_client.dart';
import '../../attendance/domain/entities/attendance_create_input.dart';
import '../../circles/presentation/circle_days.dart';

String _text(Object? value) => value?.toString() ?? '';

int _number(Object? value) => value is num ? value.toInt() : 0;

/// `GET /circles`.
final class StaffCircle {
  const StaffCircle({
    required this.id,
    required this.name,
    this.teacherId = '',
    this.mosqueId = '',
    this.status = 'ACTIVE',
    this.days = const {},
    this.start = '',
  });

  factory StaffCircle.fromJson(Map<String, dynamic> json) => StaffCircle(
    id: _text(json['id']),
    name: _text(json['name']),
    teacherId: _text(json['teacherId']),
    mosqueId: _text(json['mosqueId']),
    status: _text(json['status']).toUpperCase(),
    days: parseCircleDays(_text(json['daysOfWeek'])) ?? const {},
    start: _clock(_text(json['startTime'])),
  );

  static String _clock(String value) =>
      value.length >= 5 ? value.substring(0, 5) : value;

  final String id;
  final String name;
  final String teacherId;
  final String mosqueId;
  final String status;

  /// `SUN` … `SAT`; empty when the circle has no fixed days.
  final Set<String> days;

  /// `HH:mm`
  final String start;

  bool get active => status.isEmpty || status == 'ACTIVE';

  /// Null when the circle names no days, so nothing can be said.
  bool? meetsOn(DateTime date) =>
      days.isEmpty ? null : days.contains(kCircleDayCodes[date.weekday % 7]);
}

/// `GET /enrollments`.
final class StaffEnrollment {
  const StaffEnrollment({
    required this.id,
    required this.studentId,
    required this.circleId,
    this.studentName = '',
    this.circleName = '',
    this.status = 'ACTIVE',
  });

  factory StaffEnrollment.fromJson(Map<String, dynamic> json) =>
      StaffEnrollment(
        id: _text(json['id']),
        studentId: _text(json['studentId']),
        circleId: _text(json['circleId']),
        studentName: _text(json['studentName']),
        circleName: _text(json['circleName']),
        status: _text(json['status']).toUpperCase(),
      );

  final String id;
  final String studentId;
  final String circleId;
  final String studentName;
  final String circleName;
  final String status;

  bool get active => status.isEmpty || status == 'ACTIVE';
}

/// `GET /attendance/circle/{id}`.
final class RosterRecord {
  const RosterRecord({
    required this.id,
    required this.enrollmentId,
    required this.date,
    required this.status,
    this.absenceReason = '',
    this.documentUrl = '',
    this.excusedByFamily = false,
  });

  factory RosterRecord.fromJson(Map<String, dynamic> json) => RosterRecord(
    id: _text(json['id']),
    enrollmentId: _text(json['enrollmentId']),
    date: _text(json['sessionDate']).split('T').first,
    status: AttendanceStatus.values.contains(_text(json['status']))
        ? _text(json['status'])
        : AttendanceStatus.present,
    absenceReason: _text(json['absenceReason']),
    documentUrl: _text(json['excuseDocumentUrl']),
    excusedByFamily: json['excuseSelfSubmitted'] == true,
  );

  final String id;
  final String enrollmentId;

  /// `YYYY-MM-DD`
  final String date;
  final String status;
  final String absenceReason;
  final String documentUrl;

  /// Sent by the family and not yet confirmed by staff.
  final bool excusedByFamily;
}

/// `GET /memorization/circle/{id}`.
final class StaffRecitation {
  const StaffRecitation({
    required this.id,
    required this.studentId,
    required this.circleId,
    this.studentName = '',
    this.surah = 0,
    this.ayahFrom = 0,
    this.ayahTo = 0,
    this.date = '',
    this.selfReported = false,
    this.verified = false,
  });

  factory StaffRecitation.fromJson(Map<String, dynamic> json) =>
      StaffRecitation(
        id: _text(json['id']),
        studentId: _text(json['studentId']),
        circleId: _text(json['circleId']),
        studentName: _text(json['studentName']),
        surah: _number(json['surahNumber']),
        ayahFrom: _number(json['ayahFrom']),
        ayahTo: _number(json['ayahTo']),
        date: _text(json['sessionDate']),
        selfReported: json['selfReported'] == true,
        verified: json['verified'] == true,
      );

  final String id;
  final String studentId;
  final String circleId;
  final String studentName;
  final int surah;
  final int ayahFrom;
  final int ayahTo;
  final String date;
  final bool selfReported;
  final bool verified;

  bool get waiting => selfReported && !verified;
}

final class RankedStudent {
  const RankedStudent(this.rank, this.name, this.points);

  final int rank;
  final String name;
  final int points;
}

/// A circle's week as staff see it: full names, from the leaderboard.
final class CircleWeek {
  const CircleWeek({this.current = 0, this.target = 0, this.top = const []});

  factory CircleWeek.fromJson(Map<String, dynamic> json) {
    final challenge = json['challenge'] is Map ? json['challenge'] as Map : {};
    final all = json['all'] is List ? json['all'] as List : const [];
    return CircleWeek(
      current: _number(challenge['currentPoints']),
      target: _number(challenge['targetPoints']),
      top: [
        for (final row in all.whereType<Map<dynamic, dynamic>>())
          if (_number(row['points']) > 0)
            RankedStudent(
              _number(row['rank']),
              _text(row['fullName']),
              _number(row['points']),
            ),
      ].take(3).toList(growable: false),
    );
  }

  final int current;
  final int target;
  final List<RankedStudent> top;

  bool get completed => target > 0 && current >= target;
}

/// What staff pages read and write. Every method throws a `Failure`.
final class StaffRepository {
  StaffRepository(this._client);

  final MutationClient _client;

  static const _recent = {'page': 0, 'size': 200, 'sort': 'sessionDate,desc'};

  Future<List<StaffCircle>> circles() async =>
      (await _client.getListAll('/api/v1/circles'))
          .map(StaffCircle.fromJson)
          .toList(growable: false);

  Future<List<StaffEnrollment>> enrollments() async =>
      (await _client.getListAll('/api/v1/enrollments'))
          .map(StaffEnrollment.fromJson)
          .toList(growable: false);

  /// The newest records of a circle.
  Future<List<RosterRecord>> recentAttendance(String circleId) async =>
      (await _client.getList(
        '/api/v1/attendance/circle/$circleId',
        query: _recent,
      )).map(RosterRecord.fromJson).toList(growable: false);

  /// Every record of a circle, for any date the roster is opened on.
  Future<List<RosterRecord>> allAttendance(String circleId) async =>
      (await _client.getListAll('/api/v1/attendance/circle/$circleId'))
          .map(RosterRecord.fromJson)
          .toList(growable: false);

  Future<List<StaffRecitation>> recitations(String circleId) async =>
      (await _client.getList(
        '/api/v1/memorization/circle/$circleId',
        query: _recent,
      )).map(StaffRecitation.fromJson).toList(growable: false);

  Future<CircleWeek> week(String circleId) async => CircleWeek.fromJson(
    await _client.getMap('/api/v1/journey/circle/$circleId/leaderboard'),
  );

  Future<void> grade(String recitationId, String grade) =>
      _client.put('/api/v1/memorization/$recitationId', {'grade': grade});

  Future<List<Map<String, dynamic>>> students() =>
      _client.getListAll('/api/v1/students');

  Future<List<Map<String, dynamic>>> payments(String? mosqueId) =>
      _client.getListAll(
        mosqueId == null || mosqueId.isEmpty
            ? '/api/v1/payments'
            : '/api/v1/payments/mosque/$mosqueId',
      );

  Future<List<Map<String, dynamic>>> joinRequests() =>
      _client.getListAll('/api/v1/mosque-admins/join-requests');

  Future<List<Map<String, dynamic>>> stuckWork() =>
      _client.getListAll('/api/v1/admin/stuck-work');

  Future<Map<String, dynamic>> inviteCodes() =>
      _client.getMap('/api/v1/mosques/invite-codes');

  Future<void> reviewJoin(String id, {required bool approve}) => _client.post(
    '/api/v1/mosque-admins/join-requests/$id/${approve ? 'approve' : 'reject'}',
  );

  Future<void> decideEnrollment(
    String id, {
    required bool approve,
    String? auditReason,
  }) => _client.put('/api/v1/enrollments/$id', {
    'status': approve ? 'ACTIVE' : 'REJECTED',
  }, auditReason);
}
