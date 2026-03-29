class Labourer {
  final int id;
  final int userId;
  final List<String> skills;
  final int? yearsExperience;

  Labourer({
    required this.id,
    required this.userId,
    this.skills = const [],
    this.yearsExperience,
  });

  factory Labourer.fromJson(Map<String, dynamic> json) {
    return Labourer(
      id: json['id'] as int? ?? 0,
      userId: json['user'] as int? ?? 0,
      skills: (json['skills'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      yearsExperience: json['years_experience'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user': userId,
      'skills': skills,
      'years_experience': yearsExperience,
    };
  }
}

class CreateLabourerRequest {
  final List<String> skills;
  final int? yearsExperience;

  CreateLabourerRequest({this.skills = const [], this.yearsExperience});

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    if (skills.isNotEmpty) data['skills'] = skills;
    if (yearsExperience != null) data['years_experience'] = yearsExperience;
    return data;
  }
}
