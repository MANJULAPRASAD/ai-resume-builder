class SkillModel {
  final String id;
  final String name;
  final int? level;
  final String? category;

  SkillModel({
    required this.id,
    required this.name,
    this.level,
    this.category,
  });

  factory SkillModel.fromJson(Map<String, dynamic> json) {
    return SkillModel(
      id: json['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: json['name'] ?? '',
      level: json['level'],
      category: json['category'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'level': level,
      'category': category,
    };
  }
}