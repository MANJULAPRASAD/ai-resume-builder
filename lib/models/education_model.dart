import '../../core/utils/helpers.dart';  // ✅ Import at TOP

class EducationModel {
  final String id;
  final String school;
  final String degree;
  final String? fieldOfStudy;
  final DateTime? startDate;
  final DateTime? endDate;
  final double? gpa;
  final List<String>? achievements;

  EducationModel({
    required this.id,
    required this.school,
    required this.degree,
    this.fieldOfStudy,
    this.startDate,
    this.endDate,
    this.gpa,
    this.achievements,
  });

  // ✅ FIXED: duration getter (INSIDE the class)
  String get duration {
    if (startDate == null) return '';
    if (endDate == null) return Helpers.formatDate(startDate!);
    return '${Helpers.formatDate(startDate!)} - ${Helpers.formatDate(endDate!)}';
  }

  factory EducationModel.fromJson(Map<String, dynamic> json) {
    return EducationModel(
      id: json['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      school: json['school'] ?? '',
      degree: json['degree'] ?? '',
      fieldOfStudy: json['fieldOfStudy'],
      startDate: json['startDate'] != null 
          ? DateTime.parse(json['startDate']) 
          : null,
      endDate: json['endDate'] != null 
          ? DateTime.parse(json['endDate']) 
          : null,
      gpa: json['gpa']?.toDouble(),
      achievements: json['achievements'] != null 
          ? List<String>.from(json['achievements']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'school': school,
      'degree': degree,
      'fieldOfStudy': fieldOfStudy,
      'startDate': startDate?.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'gpa': gpa,
      'achievements': achievements,
    };
  }
}