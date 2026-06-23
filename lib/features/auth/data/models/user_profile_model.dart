import '../../domain/entities/user_profile.dart';

class UserProfileModel extends UserProfile {
  const UserProfileModel({
    required super.id,
    required super.fullName,
    required super.email,
    super.age,
    super.gender,
    super.education,
    super.occupation,
    super.interests,
    super.hobbies,
    super.personalBio,
    super.careerAspirations,
    super.profileCompletionStatus,
  });

  factory UserProfileModel.fromJson(Map<String, dynamic> json, String email) {
    // Safely parse lists of strings from postgres arrays
    List<String>? parseList(dynamic val) {
      if (val == null) return null;
      if (val is List) {
        return val.map((e) => e.toString()).toList();
      }
      return null;
    }

    return UserProfileModel(
      id: json['id'] as String,
      fullName: json['full_name'] as String? ?? '',
      email: email,
      age: json['age'] as int?,
      gender: json['gender'] as String?,
      education: json['education'] as String?,
      occupation: json['occupation'] as String?,
      interests: parseList(json['interests']),
      hobbies: parseList(json['hobbies']),
      personalBio: json['personal_bio'] as String?,
      careerAspirations: json['career_aspirations'] as String?,
      profileCompletionStatus: json['profile_completion_status'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'age': age,
      'gender': gender,
      'education': education,
      'occupation': occupation,
      'interests': interests,
      'hobbies': hobbies,
      'personal_bio': personalBio,
      'career_aspirations': careerAspirations,
      'profile_completion_status': profileCompletionStatus,
    };
  }

  factory UserProfileModel.fromEntity(UserProfile entity) {
    return UserProfileModel(
      id: entity.id,
      fullName: entity.fullName,
      email: entity.email,
      age: entity.age,
      gender: entity.gender,
      education: entity.education,
      occupation: entity.occupation,
      interests: entity.interests,
      hobbies: entity.hobbies,
      personalBio: entity.personalBio,
      careerAspirations: entity.careerAspirations,
      profileCompletionStatus: entity.profileCompletionStatus,
    );
  }
}
