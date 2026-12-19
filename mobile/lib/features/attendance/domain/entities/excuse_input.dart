import 'package:equatable/equatable.dart';

final class ExcuseInput extends Equatable {
  const ExcuseInput({
    this.absenceReason,
    this.excuseDocumentUrl,
  });

  /// One of SICK|FAMILY|TRAVEL|PERSONAL|OTHER (or free-text accepted by API).
  final String? absenceReason;
  final String? excuseDocumentUrl;

  @override
  List<Object?> get props => [absenceReason, excuseDocumentUrl];
}
