import 'package:ai_resume/models/education_model.dart';
import 'package:ai_resume/models/experience_model.dart';
import 'package:ai_resume/models/skill_model.dart';

class ResumeModel {
  final String id;
  final String userId;
  final String title;
  final String? fullName;
  final String? email;
  final String? phone;
  final String? address;
  final String? summary;
  final List<EducationModel> education;
  final List<ExperienceModel> experience;
  final List<SkillModel> skills;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? templateId;
  final String? photoBase64;

  ResumeModel({
    required this.id,
    required this.userId,
    required this.title,
    this.fullName,
    this.email,
    this.phone,
    this.address,
    this.summary,
    this.education = const [],
    this.experience = const [],
    this.skills = const [],
    this.createdAt,
    this.updatedAt,
    this.templateId,
    this.photoBase64,
  });

  factory ResumeModel.fromJson(Map<String, dynamic> json) {
    return ResumeModel(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      title: json['title'] ?? 'Untitled',
      fullName: json['fullName'],
      email: json['email'],
      phone: json['phone'],
      address: json['address'],
      summary: json['summary'],
      education: (json['education'] as List? ?? [])
          .map((e) => EducationModel.fromJson(e))
          .toList(),
      experience: (json['experience'] as List? ?? [])
          .map((e) => ExperienceModel.fromJson(e))
          .toList(),
      skills: (json['skills'] as List? ?? [])
          .map((e) => SkillModel.fromJson(e))
          .toList(),
      createdAt: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt']) 
          : null,
      updatedAt: json['updatedAt'] != null 
          ? DateTime.parse(json['updatedAt']) 
          : null,
      templateId: json['templateId'],
      photoBase64: json['photoBase64'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'address': address,
      'summary': summary,
      'education': education.map((e) => e.toJson()).toList(),
      'experience': experience.map((e) => e.toJson()).toList(),
      'skills': skills.map((s) => s.toJson()).toList(),
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'templateId': templateId,
      'photoBase64': photoBase64,
    };
  }

  // ✅ copyWith method goes HERE - AFTER toJson, not inside it!
  ResumeModel copyWith({
    String? id,
    String? userId,
    String? title,
    String? fullName,
    String? email,
    String? phone,
    String? address,
    String? summary,
    List<EducationModel>? education,
    List<ExperienceModel>? experience,
    List<SkillModel>? skills,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? templateId,
    String? photoBase64,
  }) {
    return ResumeModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      summary: summary ?? this.summary,
      education: education ?? this.education,
      experience: experience ?? this.experience,
      skills: skills ?? this.skills,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      templateId: templateId ?? this.templateId,
      photoBase64: photoBase64 ?? this.photoBase64,
    );
  }
}