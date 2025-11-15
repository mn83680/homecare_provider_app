import '../../../services_management/domain/entities/ServiceEntity.dart';

DateTime _epoch() => DateTime.fromMillisecondsSinceEpoch(0);

DateTime? _tryParseDate(dynamic v) {
  if (v == null) return null;
  final s = v.toString().trim();
  if (s.isEmpty) return null;
  return DateTime.tryParse(s);
}

class ServiceModel extends ServiceEntity {
  ServiceModel({
    required int id,
    required String name,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : super(
    id: id,
    name: name,
    createdAt: createdAt ?? _epoch(),
    updatedAt: updatedAt ?? _epoch(),
  );

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    final id = (json['id'] ?? 0) is int
        ? json['id'] as int
        : int.tryParse('${json['id']}') ?? 0;

    final name = (json['name'] ?? '').toString();

    final created =
        _tryParseDate(json['created_at'] ?? json['createdAt']) ?? _epoch();

    final updated =
        _tryParseDate(json['updated_at'] ?? json['updatedAt']) ?? _epoch();

    return ServiceModel(
      id: id,
      name: name,
      createdAt: created,
      updatedAt: updated,
    );
  }
}
