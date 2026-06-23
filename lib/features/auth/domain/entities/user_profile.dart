import 'package:equatable/equatable.dart';

class UserProfile extends Equatable {
  final String id;
  final String fullName;
  final String email;
  final int? age;
  final String? gender;
  final String? education;
  final String? occupation;
  final List<String>? interests;
  final List<String>? hobbies;
  final String? personalBio;
  final String? careerAspirations;
  final int profileCompletionStatus;

  const UserProfile({
    required this.id,
    required this.fullName,
    required this.email,
    this.age,
    this.gender,
    this.education,
    this.occupation,
    this.interests,
    this.hobbies,
    this.personalBio,
    this.careerAspirations,
    this.profileCompletionStatus = 0,
  });

  UserProfile copyWith({
    String? id,
    String? fullName,
    String? email,
    int? age,
    String? gender,
    String? education,
    String? occupation,
    List<String>? interests,
    List<String>? hobbies,
    String? personalBio,
    String? careerAspirations,
    int? profileCompletionStatus,
  }) {
    return UserProfile(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      education: education ?? this.education,
      occupation: occupation ?? this.occupation,
      interests: interests ?? this.interests,
      hobbies: hobbies ?? this.hobbies,
      personalBio: personalBio ?? this.personalBio,
      careerAspirations: careerAspirations ?? this.careerAspirations,
      profileCompletionStatus: profileCompletionStatus ?? this.profileCompletionStatus,
    );
  }

  @override
  List<Object?> get props => [
        id,
        fullName,
        email,
        age,
        gender,
        education,
        occupation,
        interests,
        hobbies,
        personalBio,
        careerAspirations,
        profileCompletionStatus,
      ];
}
