import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/widgets/app_menu.dart';
import '../../../../shared/widgets/app_drawer.dart';
import '../../../../shared/widgets/glass_card.dart'; // Import GlassCard
import '../../../../theme/app_theme.dart';
import '../../../../routes/app_router.dart';
import '../../../../shared/providers/repository_providers.dart';
import '../../../../shared/providers/localization_providers.dart';
import '../../../../models/livestock_model.dart';
import '../../../../models/drug_model.dart';
import '../../../../models/health_model.dart';
import '../../../../models/health_model.dart';
import '../../../auth/domain/auth_notifier.dart';

/// Dashboard Screen (Redesigned)
class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  List<Livestock> _livestockList = [];
  List<DrugUsage> _drugRecords = []; // Added for Withdrawal logic
  List<HealthRecord> _healthRecords = []; // Added for Upcoming Tasks logic
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchDashboardData();
  }

  Future<void> _fetchDashboardData() async {
    try {
      final livestockRepo = ref.read(livestockRepositoryProvider);
      final drugRepo = ref.read(drugRepositoryProvider);
      final healthRepo = ref.read(healthRepositoryProvider);

      // Fetch all data in parallel
      final results = await Future.wait([
        livestockRepo.getAllLivestock(pageSize: 100),
        drugRepo.getDrugRecords(pageSize: 100),
        healthRepo.getHealthRecords(pageSize: 100),
      ]);

      if (mounted) {
        setState(() {
          _livestockList = results[0] as List<Livestock>;
          _drugRecords = results[1] as List<DrugUsage>;
          _healthRecords = results[2] as List<HealthRecord>;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('DASHBOARD ERROR: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;
    final tr = ref.watch(translatorProvider);
    final totalAnimals = _livestockList.length;
    final healthyAnimals = _livestockList
        .where((a) => a.healthStatus == HealthStatus.healthy)
        .length;
    final sickAnimals = _livestockList
        .where(
          (a) =>
              a.healthStatus == HealthStatus.sick ||
              a.healthStatus == HealthStatus.quarantine,
        )
        .length;
    final healthyPercent = totalAnimals > 0
        ? ((healthyAnimals / totalAnimals) * 100).round()
        : 0;

    // --- Logic for Real Data Features ---
    final now = DateTime.now();

    // 1. Withdrawal Periods (Fuzzy Deduplicated)
    final activeFuzzyTasks = <String>{};

    // Helper to generate fuzzy key consistent with AMU Monitoring
    String getFuzzyKey(
      int livestockId,
      String drugName,
      double dosage,
      DateTime date,
    ) {
      final dayStamp = '${date.year}${date.month}${date.day}';
      final dosageKey = dosage.toStringAsFixed(1);
      return '${livestockId}_${drugName.toLowerCase()}_${dosageKey}_$dayStamp';
    }

    // Filter active withdrawals from standalone drug records
    for (var drug in _drugRecords) {
      if (drug.withdrawalPeriod != null && drug.withdrawalPeriod! > 0) {
        final withdrawalEndDate = drug.startDate.add(
          Duration(days: drug.withdrawalPeriod!),
        );
        if (now.isBefore(withdrawalEndDate)) {
          activeFuzzyTasks.add(
            getFuzzyKey(
              drug.livestockId,
              drug.drugName,
              drug.dosage,
              drug.startDate,
            ),
          );
        }
      }
    }

    // Filter active withdrawals from nested health records
    for (var record in _healthRecords) {
      for (var amu in record.amuRecords) {
        if (amu.withdrawalPeriod > 0) {
          final withdrawalEndDate = record.eventDate.add(
            Duration(days: amu.withdrawalPeriod),
          );
          if (now.isBefore(withdrawalEndDate)) {
            final dosageVal =
                double.tryParse(
                  amu.dosage.replaceAll(RegExp(r'[^0-9.]'), ''),
                ) ??
                0.0;
            activeFuzzyTasks.add(
              getFuzzyKey(
                record.livestockId,
                amu.drugName ?? 'Unknown',
                dosageVal,
                record.eventDate,
              ),
            );
          }
        }
      }
    }

    final activeWithdrawalCount = activeFuzzyTasks.length;
    final withdrawalPercent = totalAnimals > 0
        ? (activeWithdrawalCount / totalAnimals)
        : 0.0;

    // 2. Upcoming Tasks (Inference-based)
    // Rule: Vaccination Due if not recorded in last 180 days
    // Rule: Health Checkup Due if not recorded in last 90 days

    final sixMonthsAgo = now.subtract(const Duration(days: 180));
    final threeMonthsAgo = now.subtract(const Duration(days: 90));

    // Groups health records by animal to check latest events
    final Map<int, List<HealthRecord>> recordsByAnimal = {};
    for (var hr in _healthRecords) {
      recordsByAnimal.putIfAbsent(hr.livestockId, () => []).add(hr);
    }

    int vaccinationDue = 0;
    int checkupDue = 0;

    for (var animal in _livestockList) {
      final animalRecords = recordsByAnimal[animal.id] ?? [];

      // Check Vaccinations
      final lastVaccination =
          animalRecords
              .where((r) => r.eventType.toLowerCase().contains('vaccin'))
              .toList()
            ..sort((a, b) => b.eventDate.compareTo(a.eventDate));

      if (lastVaccination.isEmpty ||
          lastVaccination.first.eventDate.isBefore(sixMonthsAgo)) {
        vaccinationDue++;
      }

      // Check Checkups
      final lastCheckup =
          animalRecords
              .where((r) => r.eventType.toLowerCase().contains('check'))
              .toList()
            ..sort((a, b) => b.eventDate.compareTo(a.eventDate));

      if (lastCheckup.isEmpty ||
          lastCheckup.first.eventDate.isBefore(threeMonthsAgo)) {
        checkupDue++;
      }
    }

    // Also count future scheduled events if they exist
    final futureEvents = _healthRecords
        .where((r) => r.eventDate.isAfter(now))
        .toList();
    final scheduledVaccinations = futureEvents
        .where((e) => e.eventType.toLowerCase().contains('vaccin'))
        .length;
    final scheduledCheckups = futureEvents
        .where((e) => e.eventType.toLowerCase().contains('check'))
        .length;

    final totalVaccinationsDue = vaccinationDue + scheduledVaccinations;
    final totalCheckupsDue = checkupDue + scheduledCheckups;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          tr.t('nav.dashboard'),
          style: const TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor:
            Colors.transparent, // Glass effect handled by body gradient
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
        actions: [const ProfileMenu(), const SizedBox(width: 16)],
      ),
      drawer: const AppDrawer(),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFF8FAFC),
              Color(0xFFE2E8F0),
            ], // Light gray/blue-ish
          ),
        ),
        child: Stack(
          children: [
            // Background Orbs/Gradients
            Positioned(
              top: -100,
              left: -100,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFF10B981).withOpacity(0.1),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -100,
              right: -100,
              child: Container(
                width: 400,
                height: 400,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFF3B82F6).withOpacity(0.1),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),

            // Main Content
            Positioned.fill(
              child: SafeArea(
                child: RefreshIndicator(
                  onRefresh: _fetchDashboardData,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Welcome Header
                        const SizedBox(height: 8),

                        ShaderMask(
                          shaderCallback: (bounds) => const LinearGradient(
                            colors: [Color(0xFF10B981), Color(0xFF059669)],
                          ).createShader(bounds),
                          child: Text(
                            '${tr.t('dashboard.welcomeBack')}, ${user?.username ?? tr.t('common.farmer')}! 🌾',
                            style: Theme.of(context).textTheme.headlineMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color:
                                      Colors.white, // Required for shader mask
                                ),
                          ),
                        ),

                        Text(
                          "Here's what's happening with your farm today",
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: Colors.grey[700],
                                fontWeight: FontWeight.w500,
                              ),
                        ),
                        const SizedBox(height: 24),

                        // Stats Grid
                        GridView.count(
                          crossAxisCount: 2, // 2 columns for mobile
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 1.2,
                          children: [
                            _StatCard(
                              title: tr.t('dashboard.totalLivestock'),
                              value: totalAnimals.toString(),
                              subtitle: tr.t('dashboard.totalLivestockSub'),
                              icon: Icons.pets,
                              color: FarmColors.primaryGreen,
                              trend: '+5.2%',
                              trendUp: true,
                            ),
                            _StatCard(
                              title: tr.t('dashboard.healthyAnimals'),
                              value: healthyAnimals.toString(),
                              subtitle: tr.t('dashboard.healthyAnimalsSub'),
                              icon: Icons.check_circle,
                              color: FarmColors.success,
                              trend: '+2.1%',
                              trendUp: true,
                            ),
                            _StatCard(
                              title: tr.t('livestock.sick'),
                              value: sickAnimals.toString(),
                              subtitle: tr.t('dashboard.sickAnimalsSub'),
                              icon: Icons.warning,
                              color: FarmColors.error,
                              trend: '-1.3%',
                              trendUp: false,
                            ),
                            _StatCard(
                              title: tr.t('dashboard.complianceStatus'),
                              value: '98.5%',
                              subtitle: tr.t('dashboard.complianceStatusSub'),
                              icon: Icons.assessment,
                              color: FarmColors.info,
                              trend: '+0.8%',
                              trendUp: true,
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),

                        // Quick Actions
                        Text(
                          tr.t('dashboard.quickActions'),
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 16),
                        GlassCard(
                          width: double.infinity,
                          color: Colors.white,
                          opacity: 0.8,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    _QuickActionItem(
                                      icon: Icons.add_circle_outline,
                                      label: tr.t('dashboard.addAnimal'),
                                      color: FarmColors.primaryGreen,
                                      onTap: () =>
                                          context.pushNamed('livestock'),
                                    ),
                                    _QuickActionItem(
                                      icon: Icons.local_hospital_outlined,
                                      label: tr.t('dashboard.recordHealth'),
                                      color: FarmColors.error,
                                      onTap: () => context.pushNamed(
                                        'health-records',
                                      ), // Matching desktop parity
                                    ),
                                    _QuickActionItem(
                                      icon: Icons.agriculture_outlined,
                                      label: tr.t('dashboard.trackFeed'),
                                      color: FarmColors.success,
                                      onTap: () => context.pushNamed('feed'),
                                    ),
                                    _QuickActionItem(
                                      icon: Icons.insights_outlined,
                                      label: tr.t('dashboard.viewReports'),
                                      color: FarmColors.info,
                                      onTap: () => context.pushNamed(
                                        'yield',
                                      ), // Matching desktop's "Yield Tracking" mapping
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),

                        // Recent Activity (Mocked for now to match UI)
                        Text(
                          tr.t('dashboard.recentActivity'),
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 16),
                        GlassCard(
                          width: double.infinity,
                          color: Colors.white,
                          opacity: 0.9,
                          child: Padding(
                            padding: const EdgeInsets.all(
                              0,
                            ), // List tile handles padding
                            child: Column(
                              children: [
                                _ActivityTile(
                                  animal: 'Cow #A001',
                                  action: 'Vaccination completed',
                                  time: '2 hours ago',
                                  icon: Icons.local_hospital,
                                  color: FarmColors.success,
                                  trendUp: true,
                                ),
                                const Divider(height: 1, indent: 72),
                                _ActivityTile(
                                  animal: 'Buffalo #B002',
                                  action: 'Feed recorded - 25kg',
                                  time: '4 hours ago',
                                  icon: Icons.agriculture,
                                  color: FarmColors.info,
                                  trendUp: true,
                                ),
                                const Divider(height: 1, indent: 72),
                                _ActivityTile(
                                  animal: 'Goat #G003',
                                  action: 'Treatment started',
                                  time: '1 day ago',
                                  icon: Icons.warning,
                                  color: FarmColors.warning,
                                  trendUp: false,
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 32),

                        // Health Health Alerts (Updated for Parity with Real Data)
                        Text(
                          tr.t('dashboard.healthAlerts'),
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 16),
                        GlassCard(
                          width: double.infinity,
                          color: Colors.white,
                          opacity: 0.9,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                // Section 1: Health Status
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      tr.t('livestock.healthStatus'),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      '$healthyAnimals/$totalAnimals',
                                      style: TextStyle(color: Colors.grey[600]),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: LinearProgressIndicator(
                                    value: totalAnimals > 0
                                        ? healthyAnimals / totalAnimals
                                        : 0,
                                    backgroundColor: const Color(
                                      0xFF10B981,
                                    ).withOpacity(0.1),
                                    valueColor: const AlwaysStoppedAnimation(
                                      Color(0xFF10B981),
                                    ),
                                    minHeight: 12,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    '$healthyPercent% ${tr.t('dashboard.healthyLivestockSuffix')}',
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: 12,
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 24),

                                // Section 2: Withdrawal Periods (Real Data)
                                InkWell(
                                  onTap: () =>
                                      context.push(RoutePaths.amuMonitoring),
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 8,
                                    ),
                                    child: Column(
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              tr.t(
                                                'dashboard.withdrawalPeriods',
                                              ),
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            Row(
                                              children: [
                                                Text(
                                                  '$activeWithdrawalCount ${tr.t('dashboard.withdrawalActive')}',
                                                  style: TextStyle(
                                                    color: Colors.grey[600],
                                                    fontSize: 13,
                                                  ),
                                                ),
                                                const Icon(
                                                  Icons.chevron_right,
                                                  size: 16,
                                                  color: Colors.grey,
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                          child: LinearProgressIndicator(
                                            value: withdrawalPercent > 1.0
                                                ? 1.0
                                                : withdrawalPercent, // Capped at 100%
                                            backgroundColor: const Color(
                                              0xFFF59E0B,
                                            ).withOpacity(0.1),
                                            valueColor:
                                                const AlwaysStoppedAnimation(
                                                  Color(0xFFF59E0B),
                                                ),
                                            minHeight: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 24),

                                // Section 3: Upcoming Tasks (Real Data)
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    tr.t('dashboard.upcomingTasks'),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    // Vaccination Chip
                                    if (totalVaccinationsDue > 0)
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          right: 8.0,
                                        ),
                                        child: Chip(
                                          label: Text(
                                            '${tr.t('dashboard.vaccinationDue')} ($totalVaccinationsDue)',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 12,
                                            ),
                                          ),
                                          backgroundColor: const Color(
                                            0xFFF59E0B,
                                          ),
                                          padding: EdgeInsets.zero,
                                          materialTapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                        ),
                                      ),

                                    // Checkup Chip
                                    if (totalCheckupsDue > 0)
                                      Chip(
                                        label: Text(
                                          '${tr.t('dashboard.healthCheckup')} ($totalCheckupsDue)',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                        ),
                                        backgroundColor: const Color(
                                          0xFF3B82F6,
                                        ),
                                        padding: EdgeInsets.zero,
                                        materialTapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),

                                    // Empty State for Tasks
                                    if (totalVaccinationsDue == 0 &&
                                        totalCheckupsDue == 0)
                                      Text(
                                        tr.t('dashboard.noTasks'),
                                        style: TextStyle(
                                          color: Colors.grey[500],
                                          fontSize: 12,
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 100), // Bottom padding
                      ],
                    ),
                  ),
                ),
              ),
            ), // Closing Positioned.fill
          ],
        ),
      ),
    );
  }
}

// ... _StatCard, _QuickActionItem, _ActivityTile classes ...

/// Re-defining helper classes needed if they were cut off or to ensure file integrity

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String trend;
  final bool trendUp;

  const _StatCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.trend,
    required this.trendUp,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      color: color,
      opacity: 0.05, // Very subtle tint
      border: Border.all(color: color.withOpacity(0.2)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: color.withOpacity(
                      0.1,
                    ), // Stronger background for icon
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 16),
                ),
              ],
            ),
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 24,
                fontWeight: FontWeight.w800,
              ),
            ),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        trendUp ? Icons.trending_up : Icons.trending_down,
                        size: 12,
                        color: color,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        trend,
                        style: TextStyle(
                          color: color,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Text(
              subtitle,
              style: TextStyle(color: Colors.grey[500], fontSize: 10),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionItem({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color.withOpacity(0.1)),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  final String animal;
  final String action;
  final String time;
  final IconData icon;
  final Color color;
  final bool
  trendUp; // Added to match previous usage in file, though likely unused here.

  const _ActivityTile({
    required this.animal,
    required this.action,
    required this.time,
    required this.icon,
    required this.color,
    this.trendUp = true,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color.withOpacity(0.2), color.withOpacity(0.05)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(
        animal,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(action, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
          Text(time, style: TextStyle(color: Colors.grey[400], fontSize: 10)),
        ],
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }
}

// Simplified Box wrapper not needed as we use standard widgets.
