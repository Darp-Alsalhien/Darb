import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// In-memory API for the visual smoke tests: realistic envelopes, no network.
final class FakeApi implements HttpClientAdapter {
  FakeApi({required this.role, this.empty = false, this.fail = false});

  final String role;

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
