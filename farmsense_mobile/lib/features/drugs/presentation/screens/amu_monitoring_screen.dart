import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../theme/app_theme.dart';
import '../../../../routes/app_router.dart';
import '../../../../shared/providers/repository_providers.dart';
import '../../../../models/drug_model.dart';
import '../../../../models/drug_catalog_model.dart';
import '../../../../models/health_model.dart';
import '../widgets/amu_form_dialog.dart'; // We will create this next

class AMUMonitoringScreen extends ConsumerStatefulWidget {
  const AMUMonitoringScreen({super.key});

  @override
  ConsumerState<AMUMonitoringScreen> createState() => _AMUMonitoringScreenState();
}

class _AMUMonitoringScreenState extends ConsumerState<AMUMonitoringScreen> {
  bool _isLoading = true;
  List<DrugUsage> _records = [];

  @override
  void initState() {
    super.initState();
    _fetchRecords();
  }

  Future<void> _fetchRecords() async {
    try {
      final drugRepo = ref.read(drugRepositoryProvider);
      final healthRepo = ref.read(healthRepositoryProvider);

      // Fetch Drug Catalog, standalone AMU records, and Health records
      final results = await Future.wait([
        drugRepo.getDrugCatalog(),
        drugRepo.getDrugRecords(pageSize: 100),
        healthRepo.getHealthRecords(pageSize: 100),
      ]);

      final catalog = results[0] as List<DrugCatalogItem>;
      final standaloneRecords = results[1] as List<DrugUsage>;
      final healthRecords = results[2] as List<HealthRecord>;

      // Map catalog for quick lookup
      final catalogMap = {for (var item in catalog) item.id: item.name};

      // Convert nested AMU records from HealthRecords into DrugUsage objects
      final nestedRecords = <DrugUsage>[];
      for (var hr in healthRecords) {
        // Trace every record for manual search
        debugPrint('DEBUG: TRACE Record #${hr.id} | Type: ${hr.eventType} | Diag: ${hr.diagnosis} | Notes: ${hr.notes}');

        if (hr.amuRecords.isNotEmpty) {
          for (var amu in hr.amuRecords) {
            // Resolve drug name: Prefer field, then catalog lookup, then fallback
            String resolvedName = amu.drugName ?? 'Unknown';
            if ((resolvedName == 'Unknown' || resolvedName.isEmpty) && amu.drugId != null) {
              resolvedName = catalogMap[amu.drugId] ?? 'Unknown Drug #${amu.drugId}';
            }

            nestedRecords.add(DrugUsage(
              id: amu.id,
              livestockId: hr.livestockId,
              drugName: resolvedName,
              dosage: double.tryParse(amu.dosage.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0,
              frequency: 'N/A',
              startDate: hr.eventDate,
              reason: hr.diagnosis ?? 'Treatment',
              createdAt: hr.eventDate,
              healthRecordId: hr.id,
              withdrawalPeriod: amu.withdrawalPeriod,
            ));
          }
        } else {
          // FALLBACK: If no amuRecords, check Diagnosis/Notes for drug names
          final fullText = '${hr.diagnosis ?? ''} ${hr.notes ?? ''}'.toLowerCase();
          
          bool foundAny = false;
          for (var drug in catalog) {
            final drugNameLower = drug.name.toLowerCase();
            // Simple fuzzy match for "enro", "peni", "amox"
            final shortName = drugNameLower.length > 4 ? drugNameLower.substring(0, 4) : drugNameLower;
            
            if (fullText.contains(drugNameLower) || fullText.contains(shortName)) {
               debugPrint('DEBUG: Fallback found drug "${drug.name}" in text for Record #${hr.id}');
               nestedRecords.add(DrugUsage(
                id: 0, // Fallback records don't have separate AMU IDs
                livestockId: hr.livestockId,
                drugName: drug.name,
                dosage: 0.0, // Can't infer dosage from text reliably
                frequency: 'N/A',
                startDate: hr.eventDate,
                reason: hr.diagnosis ?? 'Found in Notes',
                createdAt: hr.eventDate,
                healthRecordId: hr.id,
                withdrawalPeriod: 0,
              ));
              foundAny = true;
            }
          }
          
          // Final desperate check for the user's "enrofloaxacion" spelling
          if (!foundAny && (fullText.contains('enro') || fullText.contains('amox'))) {
             debugPrint('DEBUG: Found partial keyword "enro/amox" but no catalog match for Record #${hr.id}');
          }
        }
      }

      if (mounted) {
        setState(() {
          final allRecords = [...standaloneRecords, ...nestedRecords];
          
          // 1. Deduplicate by ID
          final Map<int, DrugUsage> idDeduped = {};
          final List<DrugUsage> idZeroRecords = [];

          for (var r in allRecords) {
            if (r.id != 0) {
              if (!idDeduped.containsKey(r.id)) {
                idDeduped[r.id] = r;
              } else {
                final existing = idDeduped[r.id]!;
                if (existing.healthRecordId == 0 && r.healthRecordId != 0) {
                   idDeduped[r.id] = r;
                }
              }
            } else {
              idZeroRecords.add(r);
            }
          }

          // 2. Fuzzy Merge newly added (ID=0) into existing records
          final List<DrugUsage> finalRecords = idDeduped.values.toList();
          
          for (var r0 in idZeroRecords) {
            final dayStamp = '${r0.startDate.year}${r0.startDate.month}${r0.startDate.day}';
            final dosageKey = r0.dosage.toStringAsFixed(1);
            
            bool merged = false;
            for (var existing in finalRecords) {
              final exDayStamp = '${existing.startDate.year}${existing.startDate.month}${existing.startDate.day}';
              final exDosageKey = existing.dosage.toStringAsFixed(1);
              
              if (existing.livestockId == r0.livestockId &&
                  existing.drugName.toLowerCase() == r0.drugName.toLowerCase() &&
                  exDosageKey == dosageKey &&
                  exDayStamp == dayStamp) {
                merged = true;
                break;
              }
            }
            if (!merged) {
              finalRecords.add(r0);
            }
          }
          
          _records = finalRecords;
          _records.sort((a, b) {
            int cmp = b.startDate.compareTo(a.startDate);
            if (cmp == 0) return b.id.compareTo(a.id);
            return cmp;
          });
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error fetching AMU records: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showAddDialog() {
    showDialog(
      context: context,
      builder: (context) => AMUFormDialog(
        onSaved: () {
          _fetchRecords(); // Refresh list after adding
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => context.go(RoutePaths.dashboard),
        ),
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF8FAFC), Color(0xFFE2E8F0)],
          ),
        ),
        child: Stack(
          children: [
            // Background Orbs
            Positioned(
              top: -100,
              left: -100,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [const Color(0xFF3B82F6).withOpacity(0.1), Colors.transparent],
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
                    colors: [const Color(0xFF8B5CF6).withOpacity(0.1), Colors.transparent],
                  ),
                ),
              ),
            ),

            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center, // Align center
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                               ShaderMask(
                                shaderCallback: (bounds) => const LinearGradient(
                                  colors: [Color(0xFF3B82F6), Color(0xFF2563EB)],
                                ).createShader(bounds),
                                child: Text(
                                  'AMU Monitoring',
                                   style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white, 
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Monitor antimicrobial usage and ensure compliance',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Colors.grey[700],
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Desktop/Tablet Button (Hidden on small screens if prefer FAB, 
                        // but design shows top button. We keep it.)
                         Container(
                           decoration: BoxDecoration(
                             gradient: const LinearGradient(
                               colors: [Color(0xFF3B82F6), Color(0xFF2563EB)],
                             ),
                             borderRadius: BorderRadius.circular(12),
                             boxShadow: [
                               BoxShadow(
                                 color: const Color(0xFF3B82F6).withOpacity(0.4),
                                 blurRadius: 12,
                                 offset: const Offset(0, 4),
                               ),
                             ],
                           ),
                           child: Material(
                             color: Colors.transparent,
                             child: InkWell(
                               onTap: _showAddDialog,
                               borderRadius: BorderRadius.circular(12),
                               child: const Padding(
                                 padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                 child: Row(
                                   children: [
                                     Icon(Icons.add, color: Colors.white, size: 20),
                                     SizedBox(width: 8),
                                     Text(
                                       'Add Treatment',
                                       style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                     ),
                                   ],
                                 ),
                               ),
                             ),
                           ),
                         ),
                      ],
                    ),
                    const SizedBox(height: 32),

                    // Content
                    if (_isLoading)
                      const Center(child: CircularProgressIndicator())
                    else if (_records.isEmpty)
                      Expanded(
                        child: Center(
                          child: GlassCard(
                            color: Colors.white,
                            opacity: 0.9,
                            width: 500,
                            child: Padding(
                              padding: const EdgeInsets.all(32.0),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                   Container(
                                     padding: const EdgeInsets.all(24),
                                     decoration: BoxDecoration(
                                       shape: BoxShape.circle,
                                       gradient: const LinearGradient(
                                         colors: [Color(0xFF3B82F6), Color(0xFF2563EB)],
                                       ),
                                        boxShadow: [
                                         BoxShadow(
                                           color: const Color(0xFF3B82F6).withOpacity(0.3),
                                           blurRadius: 24,
                                           offset: const Offset(0, 8),
                                         ),
                                       ],
                                     ),
                                     child: const Icon(Icons.medication, color: Colors.white, size: 48),
                                   ),
                                   const SizedBox(height: 24),
                                   Text(
                                     'No Active Treatments',
                                     style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                                   ),
                                   const SizedBox(height: 16),
                                   Text(
                                     'Track antimicrobial treatments and withdrawal periods',
                                     textAlign: TextAlign.center,
                                     style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
                                   ),
                                    const SizedBox(height: 32),
                                    ElevatedButton.icon(
                                      onPressed: _showAddDialog,
                                      icon: const Icon(Icons.add),
                                      label: const Text('Start Treatment'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFF2563EB),
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      )
                    else
                      Expanded(
                        child: GridView.builder(
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                             crossAxisCount: 1, // List view effectively on mobile
                             mainAxisSpacing: 16,
                             childAspectRatio: 2.2, // Adjust card height
                          ),
                          itemCount: _records.length,
                          itemBuilder: (context, index) {
                            final record = _records[index];
                            return Card( // Using Card for now, could be GlassCard
                              elevation: 2,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                     Row(
                                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                       children: [
                                         Row(
                                           children: [
                                             CircleAvatar(
                                               backgroundColor: const Color(0xFFEBF5FF),
                                               child: const Icon(Icons.medication, color: Color(0xFF2563EB)),
                                             ),
                                             const SizedBox(width: 16),
                                              Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    record.drugName,
                                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                                  ),
                                                  Text(
                                                    'ID: ${record.id} • Health Record #${record.healthRecordId}',
                                                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                           Chip(
                                             label: Text('${record.withdrawalPeriod ?? 0} days'),
                                             backgroundColor: const Color(0xFFFEF3C7),
                                             labelStyle: const TextStyle(color: Color(0xFFD97706), fontWeight: FontWeight.bold),
                                           ),
                                         ],
                                       ),
                                       const Divider(),
                                       Column(
                                         crossAxisAlignment: CrossAxisAlignment.start,
                                         children: [
                                           Text(
                                             'Dosage: ${record.dosage}',
                                             style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF1E293B)),
                                           ),
                                           const SizedBox(height: 4),
                                           Text(
                                             'Withdrawal Period: ${record.withdrawalPeriod ?? 0} days',
                                             style: TextStyle(color: Colors.grey[600], fontSize: 14),
                                           ),
                                         ],
                                       ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
