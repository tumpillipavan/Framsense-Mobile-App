
class HealthAlert {
  final String title;
  final String subtitle;
  final String severity; // 'high', 'medium', 'low'
  final DateTime date;
  final int? relatedId; // e.g., Livestock ID

  HealthAlert({
    required this.title,
    required this.subtitle,
    required this.severity,
    required this.date,
    this.relatedId,
  });
}
