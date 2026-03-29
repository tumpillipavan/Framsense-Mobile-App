import 'package:flutter/material.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../models/livestock_model.dart';
import '../../../../theme/app_theme.dart';

/// Livestock Detail Screen
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/providers/repository_providers.dart';

/// Livestock Detail Screen
class LivestockDetailScreen extends ConsumerStatefulWidget {
  final int livestockId;

  const LivestockDetailScreen({Key? key, required this.livestockId})
      : super(key: key);

  @override
  ConsumerState<LivestockDetailScreen> createState() =>
      _LivestockDetailScreenState();
}

class _LivestockDetailScreenState extends ConsumerState<LivestockDetailScreen> {
  Livestock? _livestock;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchLivestockDetails();
  }

  Future<void> _fetchLivestockDetails() async {
    debugPrint('Fetching details for ID: ${widget.livestockId}');
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
      final livestock = await ref
          .read(livestockRepositoryProvider)
          .getLivestockById(widget.livestockId);
      
      debugPrint('Fetched Livestock: ${livestock.tagId}, ID: ${livestock.id}');
      
      setState(() {
        _livestock = livestock;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error fetching livestock details: $e');
      setState(() {
        _errorMessage = 'Failed to load livestock details: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_errorMessage != null) {
      return Scaffold(
        appBar: const CustomAppBar(title: 'Error'),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _fetchLivestockDetails,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_livestock == null) {
      return const Scaffold(
        appBar: CustomAppBar(title: 'Not Found'),
        body: Center(child: Text('Livestock not found')),
      );
    }

    final livestock = _livestock!;

    return Scaffold(
      appBar: CustomAppBar(title: livestock.tagId),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header card with health status
            FarmCard(
              backgroundColor: _getHealthColor(livestock).withOpacity(0.1),
              child: Row(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: _getHealthColor(livestock).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                        Icons.pets,
                        color: _getHealthColor(livestock),
                        size: 48),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          livestock.tagId,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                        StatusBadge(
                          label: livestock.healthStatus.displayName,
                          backgroundColor: _getHealthColor(livestock),
                          textColor: Colors.white,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Basic Information
            Text(
              'Basic Information',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            _InformationCard(
              title: 'Species',
              value: livestock.species,
              icon: Icons.pets,
            ),
            const SizedBox(height: 12),
             _InformationCard(
              title: 'Breed',
              value: livestock.breed,
              icon: Icons.category,
            ),
            const SizedBox(height: 12),
            _InformationCard(
              title: 'Gender',
              value: livestock.gender,
              icon: Icons.transgender,
            ),
            const SizedBox(height: 12),
            const SizedBox(height: 12),
            if (livestock.age > 0) ...[
              _InformationCard(
                title: 'Age',
                value: '${livestock.age} months',
                icon: Icons.calendar_today,
              ),
              const SizedBox(height: 12),
            ],
            if (livestock.weight > 0) ...[
              _InformationCard(
                title: 'Weight',
                value: '${livestock.weight} kg',
                icon: Icons.scale,
              ),
              const SizedBox(height: 12),
            ],
            _InformationCard(
              title: 'Date of Birth',
              value: livestock.dateOfBirth.toString().split(' ')[0],
              icon: Icons.date_range,
            ),
            const SizedBox(height: 24),

            // Health Information
            Text(
              'Health Information',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            _InformationCard(
              title: 'Vaccination Status',
              value: livestock.isVaccinated ? 'Vaccinated' : 'Not Vaccinated',
              icon: Icons.health_and_safety,
              valueColor: livestock.isVaccinated
                  ? FarmColors.success
                  : FarmColors.warning,
            ),
            const SizedBox(height: 12),
            _InformationCard(
              title: 'Last Checkup',
              value:
                  livestock.lastCheckupDate?.toString().split(' ')[0] ??
                      'Never',
              icon: Icons.medical_services,
            ),
            const SizedBox(height: 24),

            // Notes
            if (livestock.notes != null) ...[
              Text('Notes', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              FarmCard(
                child: Text(
                  livestock.notes!,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ],

            const SizedBox(height: 32),

            // Action buttons
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  // Edit action
                },
                child: const Text('Edit Livestock'),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  // Delete action
                },
                icon: const Icon(Icons.delete),
                label: const Text('Delete Livestock'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getHealthColor(Livestock livestock) {
    switch (livestock.healthStatus) {
      case HealthStatus.healthy:
        return FarmColors.healthy;
      case HealthStatus.sick:
        return FarmColors.sick;
      case HealthStatus.recovering:
        return FarmColors.recovering;
      case HealthStatus.quarantine:
        return FarmColors.quarantine;
    }
  }
}

/// Information Card widget
class _InformationCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color? valueColor;

  const _InformationCard({
    required this.title,
    required this.value,
    required this.icon,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return FarmCard(
      child: Row(
        children: [
          Icon(icon, color: FarmColors.primaryGreen),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: FarmColors.grey),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(color: valueColor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
