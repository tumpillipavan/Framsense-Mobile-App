import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../routes/app_router.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../theme/app_theme.dart';
import '../../../../shared/providers/repository_providers.dart';
import '../../../../models/livestock_model.dart';
import '../../../../models/drug_model.dart';

/// Drug & AMU Monitoring Screen
class DrugScreen extends ConsumerStatefulWidget {
  const DrugScreen({super.key});

  @override
  ConsumerState<DrugScreen> createState() => _DrugScreenState();
}

class _DrugScreenState extends ConsumerState<DrugScreen> {
  List<Livestock> _livestockList = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchLivestock();
  }

  Future<void> _fetchLivestock() async {
    try {
      final livestock = await ref.read(livestockRepositoryProvider).getAllLivestock(pageSize: 100);
      livestock.sort((a, b) => a.tagId.compareTo(b.tagId));
      if (mounted) {
        setState(() {
          _livestockList = livestock;
        });
      }
    } catch (e) {
      debugPrint('Error fetching livestock: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Drug & AMU Monitoring',
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(RoutePaths.dashboard),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Add Drug Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  _showAddDrugDialog(context);
                },
                icon: const Icon(Icons.add),
                label: const Text('Add Drug Record'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: FarmColors.primaryGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // AMU Status (Placeholder for now, can be real later)
            Text(
              'Antibiotic Usage Status',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),

            FarmCard(
              backgroundColor: FarmColors.warning.withOpacity(0.1),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Monthly Usage',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      Text(
                        '--', // Placeholder
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(color: FarmColors.warning),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: 0.5, // Mock value
                      minHeight: 8,
                      backgroundColor: FarmColors.warning.withOpacity(0.2),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        FarmColors.warning,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Track your usage to ensure responsible farming.',
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: FarmColors.warning),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  void _showAddDrugDialog(BuildContext context) {
    final drugController = TextEditingController();
    final dosageController = TextEditingController();
    final frequencyController = TextEditingController();
    String? selectedLivestockId;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Add Drug Record'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_livestockList.isEmpty)
                    const Text('No livestock found. Please add livestock first.', style: TextStyle(color: Colors.red))
                  else
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(labelText: 'Select Livestock'),
                      value: selectedLivestockId,
                      items: _livestockList.map((animal) {
                        return DropdownMenuItem(
                          value: animal.id.toString(),
                          child: Text('${animal.tagId} (${animal.breed})'),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() => selectedLivestockId = val);
                      },
                    ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: drugController,
                    decoration: const InputDecoration(labelText: 'Drug Name (e.g. Oxytetracycline)'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: dosageController,
                    decoration: const InputDecoration(labelText: 'Dosage (mg)'),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: frequencyController,
                    decoration: const InputDecoration(labelText: 'Frequency (e.g. Daily)'),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: _isLoading ? null : () async {
                  if (selectedLivestockId == null || 
                      drugController.text.isEmpty || 
                      dosageController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please fill all required fields')),
                    );
                    return;
                  }

                  setState(() => _isLoading = true);
                  
                  try {
                    final request = CreateDrugUsageRequest(
                      livestockId: int.parse(selectedLivestockId!),
                      drugName: drugController.text,
                      dosage: double.parse(dosageController.text),
                      frequency: frequencyController.text,
                      startDate: DateTime.now(),
                      reason: 'Treatment', // Default internal reason
                    );

                    await ref.read(drugRepositoryProvider).createDrugRecord(request);

                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Drug record added successfully!')),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error adding record: $e')),
                      );
                    }
                  } finally {
                     if (context.mounted) {
                       setState(() => _isLoading = false);
                     }
                  }
                },
                child: _isLoading 
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) 
                  : const Text('Save'),
              ),
            ],
          );
        }
      ),
    );
  }
}
