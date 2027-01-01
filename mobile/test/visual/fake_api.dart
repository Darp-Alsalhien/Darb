import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

enum FakeStudent { active, fresh, noCircle }

/// In-memory API for the visual smoke tests: realistic envelopes, no network.
final class FakeApi implements HttpClientAdapter {
  FakeApi({
    required this.role,
    this.empty = false,
    this.fail = false,
    this.student = FakeStudent.active,
    this.juz = 12,
    this.streak = 8,
    this.world,
    this.selfLogged = false,
  });

  /// Adds a recitation the student logged that nobody has graded.
  final bool selfLogged;

  final String role;

  /// Which student the journey endpoints describe.
  final FakeStudent student;
  final int juz;
  final int streak;

  /// `pathWorld` of the journey; left out when null.
  String? world;

  /// Every request as `METHOD path`, with its body.
  final requests = <({String method, String path, Object? body})>[];

  /// Every collection is empty.
  final bool empty;

  /// Every catalogue call returns a server error (profile still loads).
  final bool fail;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.path;
    requests.add((method: options.method, path: path, body: options.data));
    if (path == '/api/v1/journey/me/world') {
      world = (options.data as Map)['world'] as String;
    }
    if (fail && path != '/api/v1/me/profile') {
      return _json(500, {'success': false, 'message': 'Server unavailable'});
    }
    return _json(200, {'success': true, 'message': 'ok', 'data': _data(path)});
  }

  ResponseBody _json(int status, Object body) => ResponseBody.fromString(
        jsonEncode(body),
        status,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );

  Object? _data(String path) {
    final p = path.replaceFirst('/api/v1/', '');
    if (p == 'me/profile') return _profile;
    if (p == 'users/me') return _me;
    if (p.endsWith('invite-codes')) {
      return {
        'adminInviteCode': 'ADM-7K2Q',
        'teacherInviteCode': 'TCH-9X4M',
        'studentInviteCode': 'STU-3B8W',
      };
    }
    final parts = p.split('/');
    if (parts.first == 'journey') {
      return parts.contains('leaderboard') ? leaderboard : journey;
    }
    if (selfLogged && p == 'memorization/student/s1') {
      return const [
        {
          'id': 'h9',
          'studentId': 's1',
          'circleId': 'c1',
          'surahNumber': 36,
          'ayahFrom': 1,
          'ayahTo': 12,
          'sessionDate': '2026-12-30',
          'grade': null,
          'selfReported': true,
          'verified': false,
        },
      ];
    }
    if (parts.first == 'encouragements') {
      return student == FakeStudent.active ? _encouragements : const <Object>[];
    }
    final rows = switch (parts.first) {
      'students' => _students,
      'teachers' => _teachers,
      'circles' => _circles,
      'enrollments' => _enrollments,
      'attendance' => _attendance,
      'memorization' => _memorization,
      'achievements' => _achievements,
      'messages' => _messages,
      'notifications' => _notifications,
      'payments' => _payments,
      'reports' => _reports,
      'goals' => _goals,
      'mosques' => _mosques,
      'mosque-admins' =>
        p.endsWith('join-requests') ? _joinRequests : _mosqueAdmins,
      'parent-students' =>
        p.endsWith('my-children') ? _students.take(2).toList() : _parentLinks,
      'admin' => _stuck,
      'users' => _students,
      _ => const <Map<String, Object?>>[],
    };
    final isRecord = parts.length == 2 &&
        !const {'mine', 'my-children', 'join-requests', 'stuck-work', 'search'}
            .contains(parts[1]);
    if (isRecord) {
      for (final row in rows) {
        if (row['id'] == parts[1]) return row;
      }
      return rows.first;
    }
    if (empty) return const <Object>[];
    if (parts.first == 'memorization' && parts.length > 2 &&
        parts[1] == 'circle' && parts[2] != 'c1') {
      return const <Object>[];
    }
    return rows;
  }

  Map<String, Object?> get _profile => {
        'profileId': 'p1',
        if (role != 'SUPER_ADMIN' && role != 'NEW') ...{
          'mosqueId': 'm1',
          'mosqueName': 'مسجد النور · Al-Noor Mosque',
          'membershipStatus': 'ACTIVE',
        },
        if (role == 'STUDENT') 'studentId': 's1',
        if (role == 'TEACHER') 'teacherId': 't1',
        if (role == 'PARENT') 'parentStudentIds': ['s1', 's2'],
      };

  Map<String, Object?> get journey {
    final fresh = student != FakeStudent.active;
    final memorized = fresh ? 0 : juz;
    return {
      'studentId': 's1',
      'fullName': 'Yusuf Rahman',
      'memorizedJuz': memorized,
      'totalJuz': 30,
      'totalPoints': fresh ? 0 : 640,
      'level': {
        'number': fresh ? 1 : 4,
        'pointsInLevel': fresh ? 0 : 40,
        'pointsForNext': fresh ? 100 : 400,
      },
      'currentStreak': fresh ? 0 : streak,
      'longestStreak': fresh ? 0 : streak + 3,
      'week': {
        'start': '2026-12-28',
        'end': '2027-01-03',
        'points': fresh ? 0 : 46,
        'sessionsAttended': fresh ? 0 : 2,
        'sessionsScheduled': fresh ? 0 : 3,
        'recitations': fresh ? 0 : 2,
      },
      'history': [
        for (final (i, points) in const [20, 36, 0, 58, 44, 72, 66, 46].indexed)
          {
            'weekStart': DateTime.utc(2026, 11, 9 + i * 7)
                .toIso8601String()
                .substring(0, 10),
            'points': fresh ? 0 : points,
          },
      ],
      'badges': [
        for (final (code, target, progress) in _badges)
          {
            'code': code,
            'earned': !fresh && progress >= target,
            'progress': fresh ? 0 : progress,
            'target': target,
          },
      ],
      'nextGoal': fresh
          ? null
          : {
              'id': 'g1',
              'title': 'Finish Surah Ya-Sin',
              'dueDate': '2027-01-15',
            },
      'circles': student == FakeStudent.noCircle
          ? const <Object>[]
          : [
              {'id': 'c1', 'name': 'Al-Fajr circle'},
            ],
      'pathWorld': ?world,
    };
  }

  static const _badges = [
    ('FIRST_RECITATION', 1, 1),
    ('RECITATIONS_25', 25, 25),
    ('RECITATIONS_100', 100, 40),
    ('STREAK_7', 7, 7),
    ('STREAK_30', 30, 11),
    ('STREAK_100', 100, 11),
    ('EXCELLENT_10', 10, 10),
    ('EXCELLENT_50', 50, 14),
    ('GOALS_5', 5, 3),
    ('GOALS_20', 20, 3),
    ('GOALS_ON_TIME_5', 5, 2),
    ('JUZ_1', 1, 1),
    ('JUZ_5', 5, 5),
    ('JUZ_10', 10, 10),
    ('JUZ_15', 15, 12),
    ('JUZ_20', 20, 12),
    ('JUZ_25', 25, 12),
    ('JUZ_30', 30, 12),
    ('PERFECT_WEEK', 1, 1),
    ('COMEBACK', 1, 0),
    ('ACTIVE_WEEKS_8', 8, 5),
  ];

  Map<String, Object?> get leaderboard {
    final ranked = student == FakeStudent.active;
    return {
      'circleId': 'c1',
      'weekStart': '2026-12-28',
      'weekEnd': '2027-01-03',
      'participants': ranked ? 9 : 2,
      'top': [
        {'rank': 1, 'displayName': 'Aaliyah S.', 'points': 72, 'isMe': false},
        {'rank': 2, 'displayName': 'Bilal O.', 'points': 58, 'isMe': false},
        if (ranked)
          {'rank': 3, 'displayName': 'فاطمة ا.', 'points': 50, 'isMe': false},
      ],
      'me': ranked ? {'rank': 4, 'points': 46} : null,
      'challenge': {
        'targetPoints': 360,
        'currentPoints': ranked ? 280 : 130,
        'completed': false,
      },
    };
  }

  static const _encouragements = [
    {
      'id': 'n1',
      'studentId': 's1',
      'code': 'PROUD',
      'parentName': 'Omar Rahman',
      'createdAt': '2026-12-29T18:00:00Z',
    },
  ];

  static const _me = {
    'id': 'u1',
    'fullName': 'Maryam Al-Khatib',
    'phone': '+49 151 2345678',
    'gender': 'FEMALE',
    'dateOfBirth': '1991-04-12',
    'email': 'maryam@example.org',
  };

  static const _names = [
    'Yusuf Rahman',
    'عبد الرحمن الحسيني',
    'Aaliyah Siddiqui',
    'Maximilian-Ibrahim von Hohenberg',
    'فاطمة الزهراء',
    'Bilal Osman',
  ];

  static final _students = [
    for (var i = 0; i < _names.length; i++)
      {
        'id': 's${i + 1}',
        'userId': 'us${i + 1}',
        'fullName': _names[i],
        'email': i == 0
            ? 'yusuf-abdurrahman.rahman@moschee-frankfurt.example.org'
            : 'student${i + 1}@example.org',
        'mosqueId': 'm1',
        'mosqueName': 'Al-Noor Mosque',
        'status': i == 3
            ? 'PENDING'
            : i == 2
            ? 'WITHDRAWN'
            : 'ACTIVE',
        'memorizedJuz': 3 + i,
        'dateOfBirth': '2012-0${i + 1}-14',
        'gender': i.isEven ? 'MALE' : 'FEMALE',
      },
  ];

  static final _teachers = [
    for (final (i, name) in const [
      'Ustadh Kareem Nasser',
      'الأستاذة هدى سليم',
    ].indexed)
      {
        'id': 't${i + 1}',
        'userId': 'ut${i + 1}',
        'userName': name,
        'mosqueId': 'm1',
        'specialization': 'Tajweed',
        'bio': 'Teaches Hafs an Asim.',
        'available': true,
      },
  ];

  static final _circles = [
    for (final (i, row) in const [
      ('Al-Fajr circle', 'BEGINNER', 'ACTIVE'),
      ('حلقة النور للحفظ والمراجعة', 'MEMORIZATION', 'ACTIVE'),
      ('Wochenendkreis für Fortgeschrittene', 'ADVANCED', 'PAUSED'),
    ].indexed)
      {
        'id': 'c${i + 1}',
        'name': row.$1,
        'level': row.$2,
        'type': 'IN_PERSON',
        'status': row.$3,
        'mosqueId': 'm1',
        'mosqueName': 'Al-Noor Mosque',
        'teacherId': 't1',
        'teacherName': 'Ustadh Kareem Nasser',
        'startTime': '16:30:00',
        'daysOfWeek': 'SUN,TUE,THU',
        'endTime': '18:00:00',
        'capacity': 20,
        'roomOrLink': 'Room 2',
      },
  ];

  static final _enrollments = [
    for (var i = 0; i < _names.length; i++)
      {
        'id': 'e${i + 1}',
        'studentId': 's${i + 1}',
        'studentName': _names[i],
        'circleId': 'c1',
        'circleName': 'Al-Fajr circle',
        'mosqueId': 'm1',
        'status': i == 0
            ? 'PENDING'
            : i == 4
            ? 'WITHDRAWN'
            : 'ACTIVE',
      },
  ];

  static final _attendance = [
    for (final (i, status) in const [
      'PRESENT',
      'LATE',
      'ABSENT',
      'EXCUSED',
      'PRESENT',
    ].indexed)
      {
        'id': 'a${i + 1}',
        'enrollmentId': 'e${i + 2}',
        'studentId': 's${i + 1}',
        'studentName': _names[i],
        'circleId': 'c1',
        'circleName': 'Al-Fajr circle',
        'mosqueId': 'm1',
        'sessionDate': '2026-12-${20 - i}',
        'status': status,
        'scheduledStart': '16:30:00',
        if (status == 'LATE') 'minutesLate': 12,
      },
  ];

  static final _memorization = [
    for (final (i, row) in const [
      (67, 1, 14, 'EXCELLENT'),
      (55, 1, 25, 'VERY_GOOD'),
      (36, 13, 40, 'GOOD'),
      (18, 60, 82, 'ACCEPTABLE'),
    ].indexed)
      {
        'id': 'h${i + 1}',
        'studentId': 's1',
        'studentName': _names[i],
        'circleId': 'c1',
        'circleName': 'Al-Fajr circle',
        'enrollmentId': 'e2',
        'surahNumber': row.$1,
        'ayahFrom': row.$2,
        'ayahTo': row.$3,
        'grade': row.$4,
        'tajweedScore': 90 - i * 6,
        'sessionDate': '2026-12-${20 - i}',
        'teacherNotes': 'Watch the madd in the last ayah.',
      },
  ];

  static final _achievements = [
    for (final (i, title) in const ['Juz Amma complete', '30 Tage am Stück']
        .indexed)
      {
        'id': 'w${i + 1}',
        'title': title,
        'type': i == 0 ? 'MEMORIZATION' : 'ATTENDANCE',
        'studentId': 's1',
        'studentName': _names[0],
        'description': 'Recited in one sitting.',
        'mosqueId': 'm1',
      },
  ];

  static final _messages = [
    for (final (i, row) in const [
      ('ut1', 'Ustadh Kareem Nasser', 'us1', 'As-salamu alaykum. Please revise Al-Mulk 1 to 14 before Thursday.'),
      ('us1', 'Yusuf Rahman', 'ut1', 'Wa alaykum as-salam, I will.'),
      ('ut1', 'Ustadh Kareem Nasser', 'us1', 'بارك الله فيك، ركّز على أحكام النون الساكنة.'),
      ('us1', 'Yusuf Rahman', 'ut1', 'Can we start fifteen minutes later this week? The bus from school is delayed because of the roadworks.'),
    ].indexed)
      {
        'id': 'x${i + 1}',
        'senderId': row.$1,
        'senderName': row.$2,
        'receiverId': row.$3,
        'receiverName': row.$3 == 'us1' ? 'Yusuf Rahman' : 'Ustadh Kareem Nasser',
        'circleId': 'c1',
        'circleName': 'Al-Fajr circle',
        'content': row.$4,
        'status': 'READ',
        'createdAt': '2026-12-20T1${i + 4}:05:00Z',
      },
  ];

  static final _notifications = [
    for (final (i, row) in const [
      ('Circle moved to Room 4', 'READ'),
      ('New goal assigned: Surah Ya-Sin', 'SENT'),
    ].indexed)
      {
        'id': 'n${i + 1}',
        'title': row.$1,
        'body': 'Open Darb for the details.',
        'status': row.$2,
        'channel': 'IN_APP',
        'createdAt': '2026-12-20T09:15:00Z',
      },
  ];

  static final _payments = [
    for (final (i, status) in const ['PAID', 'PENDING', 'OVERDUE', 'PARTIAL']
        .indexed)
      {
        'id': 'y${i + 1}',
        'studentId': 's${i + 1}',
        'studentName': _names[i],
        'mosqueId': 'm1',
        'amount': 45,
        'amountPaid': status == 'PAID' ? 45 : 0,
        'status': status,
        'method': 'CASH',
        'cycle': 'MONTHLY',
        'dueDate': '2026-12-31',
      },
  ];

  static final _reports = [
    {
      'id': 'r1',
      'title': 'Attendance summary',
      'type': 'ATTENDANCE_SUMMARY',
      'mosqueId': 'm1',
      'createdAt': '2026-12-18T09:15:00Z',
    },
  ];

  static final _goals = [
    for (final (i, row) in const [
      ('Finish Surah Ya-Sin', 36, 'IN_PROGRESS'),
      ('Revise Juz 30', null, 'COMPLETED'),
      ('Review short surahs', null, null),
      ('Prepare for recitation test', null, 'ON_HOLD'),
    ].indexed)
      {
        'id': 'g${i + 1}',
        'title': row.$1,
        'targetSurah': row.$2,
        'targetJuz': i == 1 ? 30 : null,
        'status': row.$3,
        'dueDate': '2027-01-15',
      },
  ];

  static final _mosques = [
    for (final (i, name) in const ['Al-Noor Mosque', 'مسجد السلام'].indexed)
      {
        'id': 'm${i + 1}',
        'name': name,
        'city': i == 0 ? 'Frankfurt' : 'Berlin',
        'country': 'DE',
        'timezone': 'Europe/Berlin',
        'status': 'ACTIVE',
        'active': true,
      },
  ];

  static final _mosqueAdmins = [
    {
      'id': 'ma1',
      'userName': 'Samira Haddad',
      'userFullName': 'Samira Haddad',
      'mosqueId': 'm1',
      'mosqueName': 'Al-Noor Mosque',
      'permission': 'FULL_ACCESS',
      'status': 'ACTIVE',
    },
  ];

  static final _joinRequests = [
    {
      'id': 'j1',
      'userFullName': 'Maximilian-Ibrahim von Hohenberg',
      'userEmail': 'max.hohenberg@example.org',
      'status': 'PENDING',
    },
    {
      'id': 'j2',
      'userFullName': 'نور الدين',
      'userEmail': 'nour@example.org',
      'status': 'PENDING',
    },
  ];

  static final _parentLinks = [
    {
      'id': 'l1',
      'parentName': 'Omar Rahman',
      'studentName': 'Yusuf Rahman',
      'studentId': 's1',
      'relationship': 'FATHER',
      'primary': true,
    },
  ];

  static final _stuck = [
    {
      'id': 'k1',
      'kind': 'PENDING_ENROLLMENT',
      'summary': 'Enrollment waiting for 9 days',
      'mosqueId': 'm1',
      'mosqueName': 'Al-Noor Mosque',
    },
  ];
}
