import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import 'application.dart';

part 'resume.g.dart';

@HiveType(typeId: 0)
class Resume extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String fullName;

  @HiveField(2)
  String email;

  @HiveField(3)
  String phoneNumber;

  @HiveField(4)
  String address;

  @HiveField(5)
  String linkedInUrl;

  @HiveField(6)
  String portfolioUrl;

  @HiveField(7)
  List<Education> education;

  @HiveField(8)
  List<String> technicalSkills;

  @HiveField(9)
  List<String> softSkills;

  @HiveField(10)
  List<Experience> experience;

  @HiveField(11)
  DateTime createdAt;

  @HiveField(12)
  DateTime updatedAt;

  @HiveField(13, defaultValue: SyncStatus.offlineCreated)
  SyncStatus syncStatus;

  Resume({
    String? id,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    this.address = '',
    this.linkedInUrl = '',
    this.portfolioUrl = '',
    this.education = const [],
    this.technicalSkills = const [],
    this.softSkills = const [],
    this.experience = const [],
    DateTime? createdAt,
    DateTime? updatedAt,
    this.syncStatus = SyncStatus.offlineCreated,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Resume copyWith({
    String? fullName,
    String? email,
    String? phoneNumber,
    String? address,
    String? linkedInUrl,
    String? portfolioUrl,
    List<Education>? education,
    List<String>? technicalSkills,
    List<String>? softSkills,
    List<Experience>? experience,
    SyncStatus? syncStatus,
  }) {
    return Resume(
      id: id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      address: address ?? this.address,
      linkedInUrl: linkedInUrl ?? this.linkedInUrl,
      portfolioUrl: portfolioUrl ?? this.portfolioUrl,
      education: education ?? this.education,
      technicalSkills: technicalSkills ?? this.technicalSkills,
      softSkills: softSkills ?? this.softSkills,
      experience: experience ?? this.experience,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }
}

@HiveType(typeId: 1)
class Education {
  @HiveField(0)
  String collegeName;

  @HiveField(1)
  String degree;

  @HiveField(2)
  String branch;

  @HiveField(3)
  double cgpa;

  @HiveField(4)
  int startYear;

  @HiveField(5)
  int endYear;

  Education({
    required this.collegeName,
    required this.degree,
    required this.branch,
    required this.cgpa,
    required this.startYear,
    required this.endYear,
  });
}

@HiveType(typeId: 2)
class Experience {
  @HiveField(0)
  String companyName;

  @HiveField(1)
  String role;

  @HiveField(2)
  String duration;

  @HiveField(3)
  String description;

  Experience({
    required this.companyName,
    required this.role,
    required this.duration,
    required this.description,
  });
}
