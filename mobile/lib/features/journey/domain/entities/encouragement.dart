import 'package:equatable/equatable.dart';

/// Fixed messages a parent can send; there is no free text.
enum EncouragementCode {
  mashallah('MASHALLAH'),
  proud('PROUD'),
  keepGoing('KEEP_GOING'),
  wellDone('WELL_DONE'),
  dua('DUA');

  const EncouragementCode(this.apiValue);

  final String apiValue;

  static EncouragementCode? tryParse(String? raw) {
    for (final value in values) {
      if (value.apiValue == raw) return value;
    }
    return null;
  }
}

final class Encouragement extends Equatable {
  const Encouragement({
    required this.id,
    required this.studentId,
    required this.code,
    required this.parentName,
    this.createdAt,
  });

  final String id;
  final String studentId;
  final EncouragementCode code;
  final String parentName;
  final DateTime? createdAt;

  @override
  List<Object?> get props => [id, studentId, code, parentName, createdAt];
}
