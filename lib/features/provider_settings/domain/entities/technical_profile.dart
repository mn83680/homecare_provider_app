import 'package:equatable/equatable.dart';

class TechnicalProfile extends Equatable {
  final String bio;
  final int yearsInBusiness;
  final int employeeCount;
  final List<String> serviceCategories;
  final List<String> serviceRegions;
  final Map<String, dynamic> availability;

  const TechnicalProfile({
    required this.bio,
    required this.yearsInBusiness,
    required this.employeeCount,
    required this.serviceCategories,
    required this.serviceRegions,
    required this.availability,
  });

  // Helper method to create a copy with updated values
  TechnicalProfile copyWith({
    String? bio,
    int? yearsInBusiness,
    int? employeeCount,
    List<String>? serviceCategories,
    List<String>? serviceRegions,
    Map<String, dynamic>? availability,
  }) {
    return TechnicalProfile(
      bio: bio ?? this.bio,
      yearsInBusiness: yearsInBusiness ?? this.yearsInBusiness,
      employeeCount: employeeCount ?? this.employeeCount,
      serviceCategories: serviceCategories ?? this.serviceCategories,
      serviceRegions: serviceRegions ?? this.serviceRegions,
      availability: availability ?? this.availability,
    );
  }

  // ✅ الإضافة الجديدة هنا
  Map<String, dynamic> toJson() {
    return {
      'bio': bio,
      // The API expects these as strings
      'yearsInBusiness': yearsInBusiness.toString(),
      'employeeCount': employeeCount.toString(),
      'serviceCategories': serviceCategories,
      'serviceRegions': serviceRegions,
      'availability': availability,
    };
  }

  @override
  List<Object?> get props => [bio, yearsInBusiness, employeeCount, serviceCategories, serviceRegions, availability];
}