/// Health status enum
enum HealthStatus {
  healthy,
  sick,
  recovering,
  quarantine;

  String get displayName {
    switch (this) {
      case HealthStatus.healthy:
        return 'Healthy';
      case HealthStatus.sick:
        return 'Sick';
      case HealthStatus.recovering:
        return 'Recovering';
      case HealthStatus.quarantine:
        return 'Quarantine';
    }
  }

  static HealthStatus fromString(String value) {
    return HealthStatus.values.firstWhere(
      (e) => e.name.toLowerCase() == value.toLowerCase(),
      orElse: () => HealthStatus.healthy,
    );
  }
}

/// Livestock model
class Livestock {
  final int id;
  final String tagId;
  final String breed;
  final String species;
  final String gender;
  final int age; // in months
  final double weight; // in kg
  final HealthStatus healthStatus;
  final bool isVaccinated;
  final DateTime dateOfBirth;
  final DateTime? lastCheckupDate;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  Livestock({
    required this.id,
    required this.tagId,
    required this.breed,
    required this.species,
    required this.gender,
    required this.age,
    required this.weight,
    required this.healthStatus,
    required this.isVaccinated,
    required this.dateOfBirth,
    this.lastCheckupDate,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Livestock.fromJson(Map<String, dynamic> json) {
    final dob = DateTime.tryParse(json['date_of_birth'] as String? ?? '') ?? DateTime.now();
    
    int? age = json['age'] as int?;
    if (age == null || age == 0) {
       final now = DateTime.now();
       int years = now.year - dob.year;
       int months = now.month - dob.month;
       age = years * 12 + months;
       if (now.day < dob.day) {
         age--;
       }
       if (age < 0) age = 0;
    }

    // Handle gender mapping from backend (M/F) to UI (Male/Female) if needed, 
    // or keep as is if we want to display full names. 
    // Backend sends 'M' or 'F'. We can map this to 'Male'/'Female' for the UI if strictly needed,
    // but the app seems to expect 'Male'/'Female' strings in dropdowns.
    // Let's normalize incoming 'M' -> 'Male', 'F' -> 'Female' just in case.
    String genderRaw = json['gender'] as String? ?? 'female';
    String genderNormalized = genderRaw;
    if (genderRaw == 'M') genderNormalized = 'Male';
    else if (genderRaw == 'F') genderNormalized = 'Female';
    else if (genderRaw.toLowerCase() == 'male') genderNormalized = 'Male';
    else if (genderRaw.toLowerCase() == 'female') genderNormalized = 'Female';

    int parseInt(dynamic value) {
      if (value == null) return 0;
      if (value is num) return value.toInt();
      return int.tryParse(value.toString()) ?? 0;
    }

    double parseDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is num) return value.toDouble();
      return double.tryParse(value.toString()) ?? 0.0;
    }

    return Livestock(
      id: parseInt(json['id']),
      tagId: json['tag_id'] as String? ?? '',
      breed: json['breed'] as String? ?? '',
      species: json['species'] as String? ?? 'cow',
      gender: genderNormalized,
      age: age,
      weight: parseDouble(json['current_weight_kg'] ?? json['weight']),
      healthStatus: HealthStatus.fromString(json['health_status'] as String? ?? ''),
      isVaccinated: json['is_vaccinated'] is int 
          ? json['is_vaccinated'] == 1
          : json['is_vaccinated'] as bool? ?? false,
      dateOfBirth: dob,
      lastCheckupDate: json['last_checkup_date'] != null
          ? DateTime.tryParse(json['last_checkup_date'] as String)
          : null,
      notes: json['notes'] as String?,
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at']?.toString() ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    // Backend expects 'M' or 'F' for gender
    String genderCode = 'F';
    if (gender.toLowerCase().startsWith('m')) genderCode = 'M';
    
    return {
      'id': id,
      'tag_id': tagId,
      'breed': breed,
      'species': species,
      'gender': genderCode, // Fixed: M or F
      // 'age': age, // Backend calculates age from DoB usually, or ignores it? Backend code didn't show 'age' field in model, only DoB.
      // 'weight': weight, // Backend expects 'current_weight_kg'
      'current_weight_kg': weight,
      'health_status': healthStatus.name,
      // 'is_vaccinated': isVaccinated, // Backend does not have this field
      'date_of_birth': dateOfBirth.toIso8601String().split('T')[0],
      // 'last_checkup_date': lastCheckupDate?.toIso8601String(), // Backend does not have this field
      // 'notes': notes, // Backend does not have this field
      // 'created_at': createdAt.toIso8601String(), // Read-only
      // 'updated_at': updatedAt.toIso8601String(), // Read-only
    };
  }

  Livestock copyWith({
    int? id,
    String? tagId,
    String? breed,
    String? species,
    String? gender,
    int? age,
    double? weight,
    HealthStatus? healthStatus,
    bool? isVaccinated,
    DateTime? dateOfBirth,
    DateTime? lastCheckupDate,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Livestock(
      id: id ?? this.id,
      tagId: tagId ?? this.tagId,
      breed: breed ?? this.breed,
      species: species ?? this.species,
      gender: gender ?? this.gender,
      age: age ?? this.age,
      weight: weight ?? this.weight,
      healthStatus: healthStatus ?? this.healthStatus,
      isVaccinated: isVaccinated ?? this.isVaccinated,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      lastCheckupDate: lastCheckupDate ?? this.lastCheckupDate,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// Create/Update Livestock request
class CreateLivestockRequest {
  final String tagId;
  final String breed;
  final String species;
  final String gender;
  final int age;
  final double weight;
  final String healthStatus;
  final bool isVaccinated;
  final DateTime dateOfBirth;
  final String? notes;

  CreateLivestockRequest({
    required this.tagId,
    required this.breed,
    required this.species,
    required this.gender,
    required this.age,
    required this.weight,
    required this.healthStatus,
    required this.isVaccinated,
    required this.dateOfBirth,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    // Backend expects 'M' or 'F'
    String genderCode = 'F';
    if (gender.toLowerCase().startsWith('m')) genderCode = 'M';

    return {
      'tag_id': tagId,
      'breed': breed,
      'species': species,
      'gender': genderCode, // Fixed
      // 'age': age, // Not in backend model
      'current_weight_kg': weight, // Backend field
      'health_status': healthStatus,
      // 'is_vaccinated': isVaccinated, // Not in backend
      'date_of_birth': dateOfBirth.toIso8601String().split('T')[0],
      // 'notes': notes, // Not in backend
    };
  }
}
