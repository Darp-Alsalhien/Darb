import 'package:equatable/equatable.dart';

final class LookupOption extends Equatable {
  const LookupOption({
    required this.id,
    required this.label,
    this.subtitle,
    this.extra = const {},
  });

  final String id;
  final String label;
  final String? subtitle;
  final Map<String, String> extra;

  @override
  List<Object?> get props => [id, label, subtitle, extra];
}
