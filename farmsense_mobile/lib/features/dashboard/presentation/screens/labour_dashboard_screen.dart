import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/widgets/app_menu.dart';
import '../../../../theme/app_theme.dart';
import '../../../../routes/app_router.dart';
import '../../../../models/health_alert_model.dart';
import '../../../../shared/providers/repository_providers.dart';
import '../../../../shared/providers/localization_providers.dart';
import '../../../../core/services/localization_service.dart';

/// Health Alerts Provider
final healthAlertsProvider = FutureProvider<List<HealthAlert>>((ref) async {
  final repo = ref.read(healthRepositoryProvider);
  return await repo.getHealthAlerts();
});

/// Labour Dashboard Screen
class LabourDashboardScreen extends ConsumerWidget {
  const LabourDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = ref.watch(translatorProvider);
    final alertsAsync = ref.watch(healthAlertsProvider);

    return Scaffold(
      appBar: CustomAppBar(
        title: tr.t('nav.dashboard'),
        actions: const [
          ProfileMenu(),
          SizedBox(width: 16),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(healthAlertsProvider);
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome section
              FarmCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr.t('dashboard.labour.welcome'),
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      tr.t('dashboard.labour.taskSnapshot'),
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(color: FarmColors.grey),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Stats section (Simplified)
              Text(
                tr.t('dashboard.labour.assignments'),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),

              // Stats grid
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                children: [
                  _StatCard(
                    title: tr.t('dashboard.labour.assignedLivestock'),
                    value: '12',
                    icon: Icons.pets,
                    color: FarmColors.primaryGreen,
                  ),
                  _StatCard(
                    title: tr.t('dashboard.labour.tasksToday'),
                    value: '3',
                    icon: Icons.check_circle_outline,
                    color: FarmColors.warning,
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Quick Actions (Restricted)
              Text(
                tr.t('dashboard.quickActions'),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                children: [
                  _QuickActionButton(
                    icon: Icons.add_circle,
                    label: tr.t('dashboard.addAnimal'), // Labourers might still need to add livestock
                    color: FarmColors.primaryGreen,
                    onTap: () => context.pushNamed('add-livestock'),
                  ),
                  _QuickActionButton(
                    icon: Icons.list,
                    label: tr.t('nav.livestock'),
                    color: FarmColors.accentGreen,
                    onTap: () => context.pushNamed('livestock'),
                  ),
                  _QuickActionButton(
                    icon: Icons.local_drink,
                    label: tr.t('nav.yield'),
                    color: FarmColors.lightGreen,
                    onTap: () => context.pushNamed('yield'),
                  ),
                   _QuickActionButton(
                    icon: Icons.feed,
                    label: tr.t('nav.feed'), // Labourers need to log feeding
                    color: FarmColors.info,
                    onTap: () => context.pushNamed('feed'),
                  ),
                ],
              ),
               const SizedBox(height: 32),

              // Recent Alerts (Relevance to labour)
              Text(
                tr.t('dashboard.labour.urgentTasks'),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              FarmCard(
                child: alertsAsync.when(
                  data: (alerts) {
                    if (alerts.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16.0),
                        child: Center(
                          child: Text(
                            tr.t('dashboard.labour.noUrgentTasks'),
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: FarmColors.grey,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (var i = 0; i < alerts.length; i++) ...[
                           _AlertTile(
                            title: alerts[i].title,
                            subtitle: alerts[i].subtitle,
                            severity: alerts[i].severity,
                          ),
                          if (i < alerts.length - 1) const Divider(),
                        ],
                      ],
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (err, stack) => Text('Error loading alerts: $err', style: const TextStyle(color: Colors.red)),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _BottomNavigation(
        currentIndex: 0,
        tr: tr,
        onTap: (index) {
          switch (index) {
            case 0:
              break;
            case 1:
              context.pushNamed('livestock');
              break;
            case 2:
              context.pushNamed('yield');
              break;
            case 3:
              context.pushNamed('feed');
              break;
          }
        },
      ),
    );
  }
}

/// Stat Card widget
class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return FarmCard(
      backgroundColor: color.withOpacity(0.1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, size: 32, color: color),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: Theme.of(
                  context,
                ).textTheme.headlineSmall?.copyWith(color: color),
              ),
              Text(
                title,
                style: Theme.of(context).textTheme.bodySmall,
                maxLines: 2,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Quick Action Button
class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: FarmCard(
        backgroundColor: color.withOpacity(0.1),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 36, color: color),
            const SizedBox(height: 12),
            Text(
              label,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
/// Alert Tile widget
class _AlertTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final String severity;

  const _AlertTile({
    required this.title,
    required this.subtitle,
    required this.severity,
  });

  @override
  Widget build(BuildContext context) {
    Color severityColor = FarmColors.warning;
    if (severity == 'high') severityColor = FarmColors.error;
    if (severity == 'low') severityColor = FarmColors.success;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 60,
            decoration: BoxDecoration(
              color: severityColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                Text(
                  subtitle,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: FarmColors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Bottom Navigation widget
class _BottomNavigation extends StatelessWidget {
  final int currentIndex;
  final Translator tr;
  final Function(int) onTap;

  const _BottomNavigation({
    required this.currentIndex, 
    required this.tr,
    required this.onTap
  });

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      currentIndex: currentIndex,
      onTap: onTap,
      backgroundColor: FarmColors.primaryGreen,
      selectedItemColor: Colors.white,
      unselectedItemColor: Colors.white70,
      items: [
        BottomNavigationBarItem(icon: const Icon(Icons.home), label: tr.t('nav.dashboard')),
        BottomNavigationBarItem(icon: const Icon(Icons.pets), label: tr.t('nav.livestock')),
        BottomNavigationBarItem(icon: const Icon(Icons.local_drink), label: tr.t('nav.yield')),
        BottomNavigationBarItem(icon: const Icon(Icons.feed), label: tr.t('nav.feed')),
      ],
    );
  }
}
