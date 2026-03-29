/// Drug/Antibiotic usage model
class DrugUsage {
  final int id;
  final int livestockId;
  final String drugName;
  final double dosage; // in mg
  final String frequency; // daily, twice daily, etc.
  final DateTime startDate;
  final DateTime? endDate;
  final String reason;
  final String? notes;
  final DateTime createdAt;
  final int healthRecordId;
  final int? withdrawalPeriod;

  DrugUsage({
    required this.id,
    required this.livestockId,
    required this.drugName,
    required this.dosage,
    required this.frequency,
    required this.startDate,
    this.endDate,
    required this.reason,
    this.notes,
    required this.createdAt,
    this.healthRecordId = 0,
    this.withdrawalPeriod,
  });

  factory DrugUsage.fromJson(Map<String, dynamic> json) {
    double parseDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is num) return value.toDouble();
      return double.tryParse(value.toString()) ?? 0.0;
    }
    
    int parseInt(dynamic value) {
      if (value == null) return 0;
      if (value is num) return value.toInt();
      return int.tryParse(value.toString()) ?? 0;
    }

    return DrugUsage(
      id: parseInt(json['id']),
      livestockId: (json['livestock_id'] is int) 
          ? json['livestock_id'] as int 
          : (json['livestock'] is Map) 
              ? parseInt(json['livestock']['id'])
              : parseInt(json['livestock_id']),
      drugName: (json['drug_name'] ?? json['name'] ?? 'Unknown Drug').toString(),
      dosage: parseDouble(json['dosage']),
      frequency: json['frequency']?.toString() ?? 'Daily',
      startDate: DateTime.tryParse(json['start_date']?.toString() ?? '') ?? DateTime.now(),
      endDate: json['end_date'] != null
          ? DateTime.tryParse(json['end_date']?.toString() ?? '')
          : null,
      reason: json['reason']?.toString() ?? 'No reason provided',
      notes: json['notes']?.toString(),
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
      healthRecordId: (json['health_record'] is int) 
          ? json['health_record'] as int 
          : (json['health_record'] is Map) 
              ? parseInt(json['health_record']['id'])
              : parseInt(json['health_record']),
      withdrawalPeriod: json['withdrawal_period'] != null ? parseInt(json['withdrawal_period']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'livestock_id': livestockId,
      'drug_name': drugName,
      'dosage': dosage,
      'frequency': frequency,
      'start_date': startDate.toIso8601String().split('T')[0],
      'end_date': endDate?.toIso8601String().split('T')[0],
      'reason': reason,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'health_record': healthRecordId,
      'withdrawal_period': withdrawalPeriod,
    };
  }

  bool get isActive => endDate == null || endDate!.isAfter(DateTime.now());
}

class CreateDrugUsageRequest {
  final int livestockId;
  final String drugName;
  final int? drugId;
  final double dosage;
  final String? frequency; // Made optional
  final DateTime startDate;
  final DateTime? endDate;
  final String? reason; // Made optional
  final String? notes;
  final int? withdrawalPeriod; // Added
  final int? healthRecordId; // Added

  CreateDrugUsageRequest({
    required this.livestockId,
    required this.drugName,
    this.drugId,
    required this.dosage,
    this.frequency,
    required this.startDate,
    this.endDate,
    this.reason,
    this.notes,
    this.withdrawalPeriod,
    this.healthRecordId,
  });

  Map<String, dynamic> toJson() {
    return {
      'livestock_id': livestockId,
      'drug_name': drugName,
      if (drugId != null) 'drug': drugId,
      'dosage': dosage,
      'frequency': frequency ?? 'Once', // Default if null
      'start_date': startDate.toIso8601String().split('T')[0],
      'end_date': endDate?.toIso8601String().split('T')[0],
      'reason': reason ?? 'Treatment', // Default if null
      'notes': notes,
      if (withdrawalPeriod != null) 'withdrawal_period': withdrawalPeriod,
      if (healthRecordId != null) 'health_record': healthRecordId,
    };
  }
}

/// AMU (Antimicrobial Usage) Statistics
class AmuStatistics {
  final double totalUsage;
  final double percentageOfThreshold;
  final bool isAboveThreshold;
  final List<String> highUsageDrugs;
  final DateTime? lastUsageDate;

  AmuStatistics({
    required this.totalUsage,
    required this.percentageOfThreshold,
    required this.isAboveThreshold,
    required this.highUsageDrugs,
    this.lastUsageDate,
  });

  factory AmuStatistics.fromJson(Map<String, dynamic> json) {
    return AmuStatistics(
      totalUsage: (json['total_usage'] as num).toDouble(),
      percentageOfThreshold: (json['percentage_of_threshold'] as num).toDouble(),
      isAboveThreshold: json['is_above_threshold'] as bool,
      highUsageDrugs:
          List<String>.from(json['high_usage_drugs'] as List<dynamic>),
      lastUsageDate: json['last_usage_date'] != null
          ? DateTime.parse(json['last_usage_date'] as String)
          : null,
    );
  }
}
