import '../domain/entities/circle_create_input.dart';

/// Defaults match the circles table NOT NULL columns so optional UI fields
/// still produce a valid POST.
const kDefaultCircleCapacity = 20;
const kDefaultCircleStartTime = '16:00';
const kDefaultCircleEndTime = '18:00';

Map<String, dynamic> circleCreateBody(CircleCreateInput input) {
  final body = <String, dynamic>{
    'mosqueId': input.mosqueId,
    'teacherId': input.teacherId,
    'name': input.name,
    'level': input.level.apiValue,
    'type': input.type.apiValue,
    'capacity': input.capacity ?? kDefaultCircleCapacity,
    'startTime': (input.startTime != null && input.startTime!.isNotEmpty)
        ? input.startTime
        : kDefaultCircleStartTime,
    'endTime': (input.endTime != null && input.endTime!.isNotEmpty)
        ? input.endTime
        : kDefaultCircleEndTime,
  };
  if (input.status != null) {
    body['status'] = input.status!.apiValue;
  }
  if (input.daysOfWeek != null && input.daysOfWeek!.isNotEmpty) {
    body['daysOfWeek'] = input.daysOfWeek;
  }
  if (input.roomOrLink != null && input.roomOrLink!.isNotEmpty) {
    body['roomOrLink'] = input.roomOrLink;
  }
  if (input.lateThresholdMinutes != null) {
    body['lateThresholdMinutes'] = input.lateThresholdMinutes;
  }
  if (input.monthlyFee != null && input.monthlyFee!.isNotEmpty) {
    body['monthlyFee'] = input.monthlyFee;
  }
  return body;
}
