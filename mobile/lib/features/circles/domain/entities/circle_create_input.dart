import 'package:equatable/equatable.dart';

/// Mirrors web `CircleLevel`.
enum CircleLevel {
  beginner('BEGINNER'),
  intermediate('INTERMEDIATE'),
  advanced('ADVANCED'),
  memorization('MEMORIZATION'),
  ijazah('IJAZAH');

  const CircleLevel(this.apiValue);

  final String apiValue;
}

/// Mirrors web `CircleType`.
enum CircleType {
  inPerson('IN_PERSON'),
  online('ONLINE'),
  hybrid('HYBRID');

  const CircleType(this.apiValue);

  final String apiValue;
}

/// Mirrors web `CircleStatus`.
enum CircleStatus {
  planning('PLANNING'),
  active('ACTIVE'),
  paused('PAUSED'),
  ended('ENDED');

  const CircleStatus(this.apiValue);

  final String apiValue;
}

/// Body for POST `/api/v1/circles` (web `CircleCreateRequest`).
final class CircleCreateInput extends Equatable {
  const CircleCreateInput({
    required this.mosqueId,
    required this.teacherId,
    required this.name,
    required this.level,
    required this.type,
    this.status,
    this.capacity,
    this.startTime,
    this.endTime,
    this.daysOfWeek,
    this.roomOrLink,
    this.lateThresholdMinutes,
    this.monthlyFee,
  });

  final String mosqueId;
  final String teacherId;
  final String name;
  final CircleLevel level;
  final CircleType type;
  final CircleStatus? status;
  final int? capacity;

  /// `HH:mm` or `HH:mm:ss`
  final String? startTime;
  final String? endTime;
  final String? daysOfWeek;
  final String? roomOrLink;
  final int? lateThresholdMinutes;

  /// Decimal string, e.g. `"150.00"`.
  final String? monthlyFee;

  @override
  List<Object?> get props => [
        mosqueId,
        teacherId,
        name,
        level,
        type,
        status,
        capacity,
        startTime,
        endTime,
        daysOfWeek,
        roomOrLink,
        lateThresholdMinutes,
        monthlyFee,
      ];
}
