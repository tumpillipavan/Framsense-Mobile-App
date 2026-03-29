import 'package:flutter/material.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../theme/app_theme.dart';

/// AI Insights Screen
class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'AI Insights'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Insights summary
            Text(
              'Farm Intelligence',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'AI-powered recommendations based on your livestock data',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: FarmColors.grey),
            ),
            const SizedBox(height: 24),

            // Critical Insights
            Text(
              'Critical Alerts',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),

            ...[
              {
                'title': 'Low Milk Yield Detected',
                'description':
                    'Cow #123 showing reduced yield for 5 days. Recommend checkup.',
                'severity': 'high',
                'icon': Icons.local_drink,
              },
              {
                'title': 'High Antibiotic Usage',
                'description':
                    'Farm-wide antibiotic usage above safe threshold (78%). Review treatment plans.',
                'severity': 'high',
                'icon': Icons.medical_services,
              },
              {
                'title': 'Vaccination Reminder',
                'description': 'Bull #456 due for annual vaccination soon.',
                'severity': 'medium',
                'icon': Icons.health_and_safety,
              },
            ].map((insight) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _InsightCard(
                  title: insight['title'] as String,
                  description: insight['description'] as String,
                  severity: insight['severity'] as String,
                  icon: insight['icon'] as IconData,
                ),
              );
            }),

            const SizedBox(height: 24),

            // Health Recommendations
            Text(
              'Health Recommendations',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),

            FarmCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: FarmColors.success.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.lightbulb,
                          color: FarmColors.success,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Optimize Feed Mix',
                              style: Theme.of(context).textTheme.bodyLarge
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Add more protein to improve milk production',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: FarmColors.grey),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 20),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: FarmColors.info.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.info, color: FarmColors.info),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Improve Hygiene Protocol',
                              style: Theme.of(context).textTheme.bodyLarge
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Increase milking frequency during dry season',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: FarmColors.grey),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Last Updated
            Center(
              child: Text(
                'Last updated: Today at 2:45 PM',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: FarmColors.grey),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Insight Card widget
class _InsightCard extends StatelessWidget {
  final String title;
  final String description;
  final String severity;
  final IconData icon;

  const _InsightCard({
    required this.title,
    required this.description,
    required this.severity,
    required this.icon,
  });

  Color _getSeverityColor() {
    switch (severity) {
      case 'high':
        return FarmColors.error;
      case 'medium':
        return FarmColors.warning;
      case 'low':
        return FarmColors.success;
      default:
        return FarmColors.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getSeverityColor();

    return FarmCard(
      backgroundColor: color.withOpacity(0.05),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: color,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: FarmColors.grey),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('Action taken')));
              },
              style: OutlinedButton.styleFrom(side: BorderSide(color: color)),
              child: Text('Take Action', style: TextStyle(color: color)),
            ),
          ),
        ],
      ),
    );
  }
}
