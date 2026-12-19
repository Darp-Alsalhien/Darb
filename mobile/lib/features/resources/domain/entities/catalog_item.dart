import 'package:equatable/equatable.dart';

final class CatalogItem extends Equatable {
  const CatalogItem({
    required this.id,
    required this.title,
    this.subtitle,
    this.fields = const {},
  });

  final String id;
  final String title;
  final String? subtitle;
  final Map<String, String> fields;

  @override
  List<Object?> get props => [id, title, subtitle, fields];
}
