/// Yield Record model (Generic for Milk, Eggs, Meat, etc.)
class YieldRecord {
  final int id;
  final int livestockId;
  final String yieldType; // Milk, Eggs, Meat, Wool, Manure, Other
  final double quantity;
  final String unit; // Derived or stored (e.g. L, kg, count)
  final DateTime date;

  YieldRecord({
    required this.id,
    required this.livestockId,
    required this.yieldType,
    required this.quantity,
    required this.unit,
    required this.date,
  });

  factory YieldRecord.fromJson(Map<String, dynamic> json) {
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

    return YieldRecord(
      id: parseInt(json['id']),
      livestockId: parseInt(json['livestock']),
      yieldType: json['yield_type'] as String? ?? 'Milk',
      quantity: parseDouble(json['quantity']),
      unit: json['unit'] as String? ?? 'L',
      date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'livestock': livestockId,
      'yield_type': yieldType,
      'quantity': quantity,
      'unit': unit,
      'date': date.toIso8601String().split('T')[0],
    };
  }
}

/// Create Yield request
class CreateYieldRequest {
  final int livestockId;
  final String yieldType;
  final double quantity;
  final String unit;
  final DateTime date;

  CreateYieldRequest({
    required this.livestockId,
    required this.yieldType,
    required this.quantity,
    required this.unit,
    required this.date,
  });

  Map<String, dynamic> toJson() {
    return {
      'livestock': livestockId, // TS uses 'livestock'
      'yield_type': yieldType,
      'quantity': quantity,
      'unit': unit,
      'date': date.toIso8601String().split('T')[0],
    };
  }
}

/// Yield statistics
class YieldStatistics {
  final double averageYield;
  final double maxYield;
  final double minYield;
  final double totalYield;
  final int recordCount;
  final DateTime? lastRecordDate;

  YieldStatistics({
    required this.averageYield,
    required this.maxYield,
    required this.minYield,
    required this.totalYield,
    required this.recordCount,
    this.lastRecordDate,
  });

  factory YieldStatistics.fromJson(Map<String, dynamic> json) {
    return YieldStatistics(
      averageYield: (json['average_yield'] as num?)?.toDouble() ?? 0.0,
      maxYield: (json['max_yield'] as num?)?.toDouble() ?? 0.0,
      minYield: (json['min_yield'] as num?)?.toDouble() ?? 0.0,
      totalYield: (json['total_yield'] as num?)?.toDouble() ?? 0.0,
      recordCount: json['record_count'] as int? ?? 0,
      lastRecordDate: json['last_record_date'] != null
          ? DateTime.tryParse(json['last_record_date'] as String)
          : null,
    );
  }
}
