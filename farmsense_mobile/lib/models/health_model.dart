/// AMU Record model (nested in HealthRecord)
class AMURecord {
  final int id;
  final int healthRecordId;
  final int? drugId;
  final String? drugName;
  final String dosage;
  final int withdrawalPeriod;

  AMURecord({
    required this.id,
    required this.healthRecordId,
    this.drugId,
    this.drugName,
    required this.dosage,
    required this.withdrawalPeriod,
  });

  factory AMURecord.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic value) {
      if (value == null) return 0;
      if (value is num) return value.toInt();
      return int.tryParse(value.toString()) ?? 0;
    }

    return AMURecord(
      id: parseInt(json['id']),
      healthRecordId: parseInt(json['health_record']),
      drugId: json['drug'] != null ? parseInt(json['drug']) : null,
      drugName: json['drug_name']?.toString(),
      dosage: json['dosage']?.toString() ?? '',
      withdrawalPeriod: parseInt(json['withdrawal_period'] ?? 0),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'health_record': healthRecordId,
      'drug': drugId,
      'drug_name': drugName,
      'dosage': dosage,
      'withdrawal_period': withdrawalPeriod,
    };
  }
}

class HealthRecord {
  final int id;
  final int livestockId;
  final String eventType; // vaccination, sickness, check-up, treatment
  final DateTime eventDate;
  final String? notes;
  final String? diagnosis;
  final String? treatmentOutcome;
  final List<AMURecord> amuRecords;

  HealthRecord({
    required this.id,
    required this.livestockId,
    required this.eventType,
    required this.eventDate,
    this.notes,
    this.diagnosis,
    this.treatmentOutcome,
    required this.amuRecords,
  });

  factory HealthRecord.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic value) {
      if (value == null) return 0;
      if (value is num) return value.toInt();
      return int.tryParse(value.toString()) ?? 0;
    }

    return HealthRecord(
      id: parseInt(json['id']),
      livestockId: (json['livestock'] is int) 
          ? json['livestock'] as int
          : (json['livestock'] is Map)
              ? parseInt(json['livestock']['id'])
              : parseInt(json['livestock']),
      eventType: json['event_type']?.toString() ?? 'check-up',
      eventDate: DateTime.tryParse(json['event_date']?.toString() ?? '') ?? DateTime.now(),
      notes: json['notes']?.toString(),
      diagnosis: json['diagnosis']?.toString(),
      treatmentOutcome: json['treatment_outcome']?.toString(),
      amuRecords: (json['amu_records'] as List<dynamic>?)
              ?.map((e) => AMURecord.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'livestock': livestockId,
      'event_type': eventType,
      'event_date': eventDate.toIso8601String(),
      'notes': notes,
      'diagnosis': diagnosis,
      'treatment_outcome': treatmentOutcome,
      'amu_records': amuRecords.map((e) => e.toJson()).toList(),
    };
  }
}

class CreateHealthRecordRequest {
  final int livestockId;
  final String eventType;
  final DateTime eventDate;
  final String? diagnosis;
  final String? treatmentOutcome;
  final String? notes;
  final List<Map<String, dynamic>> amuRecords; // For creating nested records if supported

  CreateHealthRecordRequest({
    required this.livestockId,
    required this.eventType,
    required this.eventDate,
    this.diagnosis,
    this.treatmentOutcome,
    this.notes,
    this.amuRecords = const [],
  });

  Map<String, dynamic> toJson() {
    return {
      'livestock': livestockId,
      'event_type': eventType,
      'event_date': eventDate.toIso8601String().split('T')[0],
      'diagnosis': diagnosis,
      'treatment_outcome': treatmentOutcome,
      'notes': notes,
      'amu_records': amuRecords,
    };
  }
}
