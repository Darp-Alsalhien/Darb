import 'package:equatable/equatable.dart';

final class WorkspaceProfile extends Equatable {
  const WorkspaceProfile({
    required this.profileId,
    this.mosqueId,
    this.teacherId,
    this.studentId,
    this.parentStudentIds = const [],
    this.membershipStatus,
    this.mosqueName,
    this.pendingMosqueName,
  });

  final String profileId;
  final String? mosqueId;
  final String? teacherId;
  final String? studentId;
  final List<String> parentStudentIds;
  final String? membershipStatus;
  final String? mosqueName;
  final String? pendingMosqueName;

  @override
  List<Object?> get props => [
        profileId,
        mosqueId,
        teacherId,
        studentId,
        parentStudentIds,
        membershipStatus,
        mosqueName,
        pendingMosqueName,
      ];
}
