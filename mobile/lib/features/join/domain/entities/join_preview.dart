import 'package:equatable/equatable.dart';

final class JoinPreview extends Equatable {
  const JoinPreview({
    required this.mosqueName,
    this.studentName,
    this.addressSummary,
  });

  final String mosqueName;
  final String? studentName;
  final String? addressSummary;

  String get displayLabel {
    final student = studentName;
    if (student != null && student.isNotEmpty) {
      return '$mosqueName · $student';
    }
    final address = addressSummary;
    if (address != null && address.isNotEmpty) {
      return '$mosqueName · $address';
    }
    return mosqueName;
  }

  @override
  List<Object?> get props => [mosqueName, studentName, addressSummary];
}
