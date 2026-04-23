import '../../core/utils/helpers.dart';

class ExperienceModel {
  final String id;
  final String company;
  final String position;
  final String? location;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool current;
  final String? description;
  final List<String>? highlights;

  ExperienceModel({
    required this.id,
    required this.company,
    required this.position,
    this.location,
    this.startDate,
    this.endDate,
    this.current = false,
    this.description,
    this.highlights,
  });

  // ✅ FIXED duration getter
  String get duration {
    if (startDate == null) return '';
    if (current) return '${Helpers.formatDate(startDate!)} - Present';
    if (endDate == null) return Helpers.formatDate(startDate!);
    return '${Helpers.formatDate(startDate!)} - ${Helpers.formatDate(endDate!)}';
  }

  factory ExperienceModel.fromJson(Map<String, dynamic> json) {
    return ExperienceModel(
      id: json['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      company: json['company'] ?? '',
      position: json['position'] ?? '',
      location: json['location'],
      startDate: json['startDate'] != null 
          ? DateTime.parse(json['startDate']) 
          : null,
      endDate: json['endDate'] != null 
          ? DateTime.parse(json['endDate']) 
          : null,
      current: json['current'] ?? false,
      description: json['description'],
      highlights: json['highlights'] != null 
          ? List<String>.from(json['highlights']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'company': company,
      'position': position,
      'location': location,
      'startDate': startDate?.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'current': current,
      'description': description,
      'highlights': highlights,
    };
  }
}