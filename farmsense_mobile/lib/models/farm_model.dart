class Farm {
  final int id;
  final String name;
  final String location;
  final int ownerId; // User ID

  Farm({
    required this.id,
    required this.name,
    required this.location,
    required this.ownerId,
  });

  factory Farm.fromJson(Map<String, dynamic> json) {
    return Farm(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      location: json['location'] as String? ?? '',
      ownerId: json['owner'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'location': location,
      'owner': ownerId,
    };
  }
}

class CreateFarmRequest {
  final String name;
  final String location;

  CreateFarmRequest({required this.name, required this.location});

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'location': location,
    };
  }
}
