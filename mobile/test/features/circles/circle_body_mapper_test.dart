import 'package:darb_mobile/features/circles/data/circle_body_mapper.dart';
import 'package:darb_mobile/features/circles/domain/entities/circle_create_input.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('circle create fills required capacity and session times', () {
    final body = circleCreateBody(
      const CircleCreateInput(
        mosqueId: 'm',
        teacherId: 't',
        name: 'Halaqa',
        level: CircleLevel.beginner,
        type: CircleType.inPerson,
      ),
    );

    expect(body['capacity'], kDefaultCircleCapacity);
    expect(body['startTime'], kDefaultCircleStartTime);
    expect(body['endTime'], kDefaultCircleEndTime);
    expect(body['level'], 'BEGINNER');
    expect(body['type'], 'IN_PERSON');
  });

  test('circle create keeps provided capacity and times', () {
    final body = circleCreateBody(
      const CircleCreateInput(
        mosqueId: 'm',
        teacherId: 't',
        name: 'Halaqa',
        level: CircleLevel.advanced,
        type: CircleType.online,
        capacity: 12,
        startTime: '09:30',
        endTime: '11:00',
      ),
    );

    expect(body['capacity'], 12);
    expect(body['startTime'], '09:30');
    expect(body['endTime'], '11:00');
  });
}
