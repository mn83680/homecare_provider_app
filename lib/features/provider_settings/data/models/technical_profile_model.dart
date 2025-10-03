import '../../domain/entities/technical_profile.dart';

class TechnicalProfileModel extends TechnicalProfile {
  const TechnicalProfileModel({
    required super.bio,
    required super.yearsInBusiness,
    required super.employeeCount,
    required super.serviceCategories,
    required super.serviceRegions,
    required super.availability,
  });

  factory TechnicalProfileModel.fromJson(Map<String, dynamic> json) {
    return TechnicalProfileModel(
      bio: json['bio'] ?? '',
      yearsInBusiness: json['yearsInBusiness'] is String ? int.tryParse(json['yearsInBusiness']) ?? 0 : json['yearsInBusiness'] ?? 0,
      employeeCount: json['employeeCount'] is String ? int.tryParse(json['employeeCount']) ?? 0 : json['employeeCount'] ?? 1,
      serviceCategories: List<String>.from(json['serviceCategories'] ?? []),
      serviceRegions: List<String>.from(json['serviceRegions'] ?? []),
      availability: Map<String, dynamic>.from(json['availability'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bio': bio,
      'yearsInBusiness': yearsInBusiness.toString(),
      'employeeCount': employeeCount.toString(),
      'serviceCategories': serviceCategories,
      'serviceRegions': serviceRegions,
      'availability': availability,
    };
  }
}