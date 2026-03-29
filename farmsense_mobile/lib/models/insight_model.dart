import 'package:flutter/material.dart';

/// AI Insight model
class AiInsight {
  final int id;
  final int livestockId;
  final String insightType; // health, productivity, nutrition, etc.
  final String title;
  final String description;
  final String severity; // low, medium, high
  final String? recommendation;
  final bool isResolved;
  final DateTime createdAt;

  AiInsight({
    required this.id,
    required this.livestockId,
    required this.insightType,
    required this.title,
    required this.description,
    required this.severity,
    this.recommendation,
    required this.isResolved,
    required this.createdAt,
  });

  factory AiInsight.fromJson(Map<String, dynamic> json) {
    return AiInsight(
      id: json['id'] as int? ?? 0,
      livestockId: json['livestock_id'] as int? ?? 0,
      insightType: json['insight_type'] as String? ?? 'general',
      title: json['title'] as String? ?? 'Untitled Insight',
      description: json['description'] as String? ?? 'No description available',
      severity: json['severity'] as String? ?? 'low',
      recommendation: json['recommendation'] as String?,
      isResolved: json['is_resolved'] as bool? ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'livestock_id': livestockId,
      'insight_type': insightType,
      'title': title,
      'description': description,
      'severity': severity,
      'recommendation': recommendation,
      'is_resolved': isResolved,
      'created_at': createdAt.toIso8601String(),
    };
  }

  Color getColorBySeverity() {
    switch (severity.toLowerCase()) {
      case 'high':
        return const Color(0xFFE53935);
      case 'medium':
        return const Color(0xFFFB8C00);
      case 'low':
        return const Color(0xFF7CB342);
      default:
        return const Color(0xFF1976D2);
    }
  }
}

/// Farm summary insights
class FarmSummary {
  final int totalLivestock;
  final int healthyCount;
  final int sickCount;
  final double totalMilkYield;
  final double averageMilkYield;
  final int activeAntibiotics;
  final double amuPercentage;
  final List<AiInsight> criticalInsights;
  final DateTime? lastUpdated;

  FarmSummary({
    required this.totalLivestock,
    required this.healthyCount,
    required this.sickCount,
    required this.totalMilkYield,
    required this.averageMilkYield,
    required this.activeAntibiotics,
    required this.amuPercentage,
    required this.criticalInsights,
    this.lastUpdated,
  });

  factory FarmSummary.fromJson(Map<String, dynamic> json) {
    return FarmSummary(
      totalLivestock: json['total_livestock'] as int,
      healthyCount: json['healthy_count'] as int,
      sickCount: json['sick_count'] as int,
      totalMilkYield: (json['total_milk_yield'] as num).toDouble(),
      averageMilkYield: (json['average_milk_yield'] as num).toDouble(),
      activeAntibiotics: json['active_antibiotics'] as int,
      amuPercentage: (json['amu_percentage'] as num).toDouble(),
      criticalInsights: (json['critical_insights'] as List<dynamic>)
          .map((e) => AiInsight.fromJson(e as Map<String, dynamic>))
          .toList(),
      lastUpdated: json['last_updated'] != null
          ? DateTime.parse(json['last_updated'] as String)
          : null,
    );
  }
}

/// Dashboard statistics
class DashboardStats {
  final double totalMilkToday;
  final int totalActiveTreatments;
  final int pendingAlerts;
  final double livestockHealthScore;

  DashboardStats({
    required this.totalMilkToday,
    required this.totalActiveTreatments,
    required this.pendingAlerts,
    required this.livestockHealthScore,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      totalMilkToday: (json['total_milk_today'] as num).toDouble(),
      totalActiveTreatments: json['total_active_treatments'] as int,
      pendingAlerts: json['pending_alerts'] as int,
      livestockHealthScore: (json['livestock_health_score'] as num).toDouble(),
    );
  }
}
