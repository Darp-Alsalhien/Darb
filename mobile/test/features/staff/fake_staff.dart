import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

typedef Sent = ({
  String method,
  String path,
  Object? body,
  Map<String, dynamic> headers,
});

/// The API as staff see it; "today" is Thursday 2026-12-31.
///
/// Students and parents get 403 where the real server refuses them.
final class FakeStaff implements HttpClientAdapter {
  FakeStaff({this.role = 'TEACHER'});

  final String role;

  /// A request whose `METHOD path` contains one of these answers 500.
  final failing = <String>{};
  final requests = <Sent>[];

  /// Attendance written in this test, by enrollment.
  final _attendance = <String, Map<String, Object?>>{};
  final _grades = <String, String>{};

  /// A family sent an excuse for today.
  bool excuse = true;
  String? circles;

  /// Every student of the first circle has a record for today.
  bool allRecorded = false;

  List<Sent> get writes =>
      requests.where((r) => r.method != 'GET').toList(growable: false);

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.path.replaceFirst('/api/v1/', '');
    final method = options.method;
    requests.add((
      method: method,
      path: path,
      body: options.data,
      headers: Map.of(options.headers),
    ));
    if (failing.any('$method $path'.contains)) {
      return _json(500, {'success': false, 'message': 'Server unavailable'});
    }
    if (_refused(method, path)) {
      return _json(403, {'success': false, 'message': 'Forbidden'});
    }
    return _json(200, {
      'success': true,
      'message': 'ok',
      'data': _data(method, path, options.data),
    });
  }

  bool _refused(String method, String path) {
    if (role != 'STUDENT' && role != 'PARENT') return false;
    return path == 'attendance' ||
        path.startsWith('attendance/circle/') ||
        path.startsWith('memorization/circle/') ||
        path == 'enrollments' ||
        path == 'students' ||
        path.startsWith('achievements/mosque/') ||
        (method != 'GET' &&
            path.startsWith('attendance') &&
            !path.endsWith('excuse'));
  }

  ResponseBody _json(int status, Object body) => ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  static const students = {
    's1': 'Yusuf Rahman',
    's2': 'عبد الرحمن الحسيني',
    's3': 'Aaliyah Siddiqui',
    's4': 'Maximilian-Ibrahim von Hohenberg',
    's5': 'Maryam Al-Khatib',
    's6': 'Lukas Bergmann',
    's7': 'آمنة الزهراء',
  };

  static const circleNames = {'c1': 'Al-Fajr circle', 'c2': 'حلقة النور للحفظ'};

  Map<String, Object?> _enrollment(int i, {String status = 'ACTIVE'}) {
    final circle = i <= 5 ? 'c1' : 'c2';
    return {
      'id': 'e$i',
      'studentId': 's$i',
      'studentName': students['s$i'],
      'circleId': circle,
      'circleName': circleNames[circle],
      'status': status,
    };
  }

  List<Map<String, Object?>> get _enrollments => [
    for (var i = 1; i <= 7; i++) _enrollment(i),
    {
      'id': 'e8',
      'studentId': 's6',
      'studentName': students['s6'],
      'circleId': 'c1',
      'circleName': circleNames['c1'],
      'status': 'PENDING',
    },
  ];

  Map<String, Object?> _record(
    String id,
    String enrollment,
    String date,
    String status, {
    bool excused = false,
  }) {
    final index = int.parse(enrollment.substring(1));
    return {
      'id': id,
      'enrollmentId': enrollment,
      'studentName': students['s$index'],
      'circleId': 'c1',
      'circleName': circleNames['c1'],
      'sessionDate': date,
      'status': status,
      'scheduledStart': '05:30:00',
      'excuseSelfSubmitted': excused,
      if (excused) 'absenceReason': 'SICK',
      if (excused) 'excuseDocumentUrl': 'https://example.org/note.pdf',
    };
  }

  List<Map<String, Object?>> _circleAttendance(String circle) {
    if (circle != 'c1') return [];
    final rows = <String, Map<String, Object?>>{
      for (final r in [
        _record('a1', 'e3', '2026-12-30', 'ABSENT'),
        _record('a2', 'e3', '2026-12-23', 'ABSENT'),
        _record('a3', 'e1', '2026-12-30', 'PRESENT'),
        if (excuse) _record('a4', 'e5', '2026-12-31', 'EXCUSED', excused: true),
        if (allRecorded)
          for (var i = 1; i <= 4; i++)
            _record('t$i', 'e$i', '2026-12-31', 'PRESENT'),
      ])
        r['id']! as String: r,
    };
    for (final r in _attendance.values) {
      rows[r['id']! as String] = r;
    }
    return rows.values.toList();
  }

  List<Map<String, Object?>> _recitations(String circle) {
    if (circle != 'c1') return [];
    return [
      for (final (id, i, surah, date, mine) in [
        ('h1', 1, 36, '2026-12-29', true),
        ('h2', 2, 67, '2026-12-30', true),
        ('h3', 4, 18, '2026-12-28', false),
      ])
        {
          'id': id,
          'studentId': 's$i',
          'studentName': students['s$i'],
          'circleId': 'c1',
          'surahNumber': surah,
          'ayahFrom': 1,
          'ayahTo': 12,
          'sessionDate': date,
          'grade': _grades[id] ?? (mine ? null : 'VERY_GOOD'),
          'selfReported': mine,
          'verified': !mine || _grades.containsKey(id),
        },
    ];
  }

  List<Map<String, Object?>> get _circles => [
    for (final (id, days, start) in [
      ('c1', 'MON,WED,THU', '05:30:00'),
      ('c2', 'TUE', '17:00:00'),
    ])
      {
        'id': id,
        'name': circleNames[id],
        'mosqueId': 'm1',
        'teacherId': 't1',
        'teacherName': 'Maryam Al-Khatib',
        'status': 'ACTIVE',
        'daysOfWeek': days,
        'startTime': start,
      },
  ];

  Object? _data(String method, String path, Object? body) {
    final parts = path.split('/');
    if (method != 'GET') {
      if (path == 'attendance') {
        final b = body as Map;
        final e = b['enrollmentId'] as String;
        return _attendance[e] = _record(
          'new-$e',
          e,
          b['sessionDate'] as String,
          b['status'] as String,
        );
      }
      if (parts.first == 'attendance' && method == 'PUT') {
        final old = _circleAttendance('c1')
            .firstWhere((r) => r['id'] == parts[1]);
        final e = old['enrollmentId']! as String;
        return _attendance[e] = _record(
          parts[1],
          e,
          old['sessionDate']! as String,
          (body as Map)['status'] as String,
        );
      }
      if (parts.first == 'memorization') {
        _grades[parts[1]] = (body as Map)['grade'] as String;
      }
      return <String, Object?>{};
    }
    if (path == 'me/profile') {
      return {
        'profileId': 'p1',
        if (role != 'SUPER_ADMIN') ...{
          'mosqueId': 'm1',
          'mosqueName': 'مسجد النور · Al-Noor Mosque',
          'membershipStatus': 'ACTIVE',
        },
        if (role == 'TEACHER') 'teacherId': 't1',
        if (role == 'STUDENT') 'studentId': 's1',
        if (role == 'PARENT') 'parentStudentIds': ['s1', 's2'],
      };
    }
    if (path == 'circles') return _circles;
    if (parts.first == 'circles') {
      return _circles.firstWhere((c) => c['id'] == parts[1]);
    }
    if (path == 'enrollments') return _enrollments;
    if (path.startsWith('enrollments/student/')) {
      return [_enrollments.first];
    }
    if (parts.first == 'enrollments') {
      return _enrollments.firstWhere((e) => e['id'] == parts[1]);
    }
    if (path.startsWith('attendance/circle/')) {
      return _circleAttendance(parts[2]);
    }
    if (path.startsWith('attendance/student/') || path == 'attendance') {
      return _circleAttendance('c1');
    }
    if (parts.first == 'attendance') {
      return _circleAttendance('c1').firstWhere((r) => r['id'] == parts[1]);
    }
    if (path.startsWith('memorization/circle/')) return _recitations(parts[2]);
    if (path.startsWith('memorization/student/')) return _recitations('c1');
    if (parts.first == 'memorization') {
      return _recitations('c1').firstWhere((r) => r['id'] == parts[1]);
    }
    if (path.endsWith('leaderboard')) {
      return {
        'circleId': parts[2],
        'participants': 5,
        'top': <Object>[],
        'challenge': {
          'targetPoints': parts[2] == 'c1' ? 200 : 80,
          'currentPoints': parts[2] == 'c1' ? 146 : 0,
          'completed': false,
        },
        'all': [
          if (parts[2] == 'c1')
            for (final (rank, id, points) in [
              (1, 's1', 52),
              (2, 's2', 41),
              (3, 's5', 33),
              (4, 's4', 20),
            ])
              {
                'rank': rank,
                'studentId': id,
                'fullName': students[id],
                'points': points,
              },
        ],
      };
    }
    if (path.startsWith('journey/student/')) {
      return {
        'studentId': parts[2],
        'fullName': students[parts[2]],
        'memorizedJuz': 12,
        'totalJuz': 30,
        'totalPoints': 640,
        'level': {'number': 4, 'pointsInLevel': 40, 'pointsForNext': 400},
        'currentStreak': 8,
        'longestStreak': 11,
        'week': {
          'start': '2026-12-28',
          'end': '2027-01-03',
          'points': 52,
          'sessionsAttended': 2,
          'sessionsScheduled': 3,
          'recitations': 1,
        },
        'history': <Object>[],
        'badges': <Object>[],
        'circles': [
          {'id': 'c1', 'name': circleNames['c1']},
        ],
      };
    }
    if (path == 'students') {
      return [
        for (final entry in students.entries)
          {
            'id': entry.key,
            'userId': 'u-${entry.key}',
            'fullName': entry.value,
            'mosqueId': 'm1',
            'status': 'ACTIVE',
          },
      ];
    }
    if (parts.first == 'students') {
      return {
        'id': parts[1],
        'fullName': students[parts[1]],
        'mosqueId': 'm1',
        'status': 'ACTIVE',
      };
    }
    if (path.startsWith('achievements/student/')) {
      return [
        {
          'id': 'w1',
          'studentId': 's1',
          'studentName': students['s1'],
          'type': 'RECITATION',
          'title': 'Beautiful recitation',
        },
      ];
    }
    if (path.startsWith('payments')) {
      return [
        {'id': 'y1', 'status': 'OVERDUE', 'mosqueId': 'm1'},
      ];
    }
    if (path == 'mosque-admins/join-requests') {
      return [
        {
          'id': 'j1',
          'userFullName': 'Samira Haddad',
          'userEmail': 'samira@example.org',
          'status': 'PENDING',
          'mosqueId': 'm1',
        },
      ];
    }
    if (path == 'admin/stuck-work') {
      return [
        {
          'kind': 'PENDING_JOIN',
          'mosqueId': 'm1',
          'mosqueName': 'مسجد النور',
          'resourceId': 'j1',
          'summary': 'Samira Haddad',
        },
      ];
    }
    if (path == 'mosques/invite-codes') {
      return {
        'adminInviteCode': 'ADM-7K2Q',
        'teacherInviteCode': 'TCH-9X4M',
        'studentInviteCode': 'STU-3B8W',
      };
    }
    if (path == 'mosques') {
      return [
        {'id': 'm1', 'name': 'مسجد النور · Al-Noor Mosque', 'city': 'Berlin'},
      ];
    }
    if (parts.first == 'mosque-admins') {
      final row = {
        'id': 'ma1',
        'userFullName': 'Samira Haddad',
        'mosqueId': 'm1',
        'permission': 'FULL_ACCESS',
      };
      return parts.length == 1 ? [row] : row;
    }
    if (parts.first == 'parent-students') {
      final row = {
        'id': 'ps1',
        'parentName': 'Omar Rahman',
        'studentName': students['s1'],
        'studentId': 's1',
        'relationship': 'Father',
      };
      return parts.length == 1 ? [row] : row;
    }
    if (path == 'users/search') {
      return [
        {'id': 'u9', 'fullName': 'Omar Rahman', 'email': 'omar@example.org'},
      ];
    }
    if (path == 'messages/mine') {
      return [
        {
          'id': 'msg1',
          'circleId': 'c1',
          'circleName': circleNames['c1'],
          'senderId': 'u-t',
          'senderName': 'Maryam Al-Khatib',
          'receiverId': 'u9',
          'content': 'See you at Fajr, in shaa Allah.',
          'status': 'READ',
          'createdAt': '2026-12-30T08:00:00Z',
        },
      ];
    }
    return const <Object>[];
  }
}
