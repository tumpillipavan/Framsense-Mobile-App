
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../theme/app_theme.dart';
import '../../../../shared/providers/repository_providers.dart';
import '../../../../models/drug_model.dart';
import '../../../../models/drug_catalog_model.dart';
import '../../../../models/health_model.dart';
import '../../../voice_demo/presentation/widgets/voice_input_dialog.dart';

class AMUFormDialog extends ConsumerStatefulWidget {
  final VoidCallback onSaved;

  const AMUFormDialog({super.key, required this.onSaved});

  @override
  ConsumerState<AMUFormDialog> createState() => _AMUFormDialogState();
}

class _AMUFormDialogState extends ConsumerState<AMUFormDialog> {
  final _formKey = GlobalKey<FormState>();
  
  // Form Fields
  int? _selectedLivestockId;
  String? _selectedDrugName;
  final TextEditingController _dosageController = TextEditingController();
  final TextEditingController _withdrawalPeriodController = TextEditingController(); // Replaces Frequency/Reason/Notes

  bool _isLoading = false;
  List<DrugCatalogItem> _drugCatalog = [];
  bool _loadingCatalog = true;

  @override
  void initState() {
    super.initState();
    _loadDrugCatalog();
  }

  Future<void> _loadDrugCatalog() async {
    try {
      final catalog = await ref.read(drugRepositoryProvider).getDrugCatalog();
      if (mounted) {
        setState(() {
          _drugCatalog = catalog;
          _loadingCatalog = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading drug catalog: $e');
      if (mounted) setState(() => _loadingCatalog = false);
    }
  }

  @override
  void dispose() {
    _dosageController.dispose();
    _withdrawalPeriodController.dispose();
    super.dispose();
  }

  Future<void> _showVoiceInput() async {
    final result = await showDialog<String>(
      context: context,
      builder: (context) => const VoiceInputDialog(
        title: 'Voice AMU Treatment',
        subtitle: 'Speak treatment details naturally. Example: "COW-001 treated with Penicillin 10ml, 7 days withdrawal"',
        examples: [
          'COW-001 treated with Penicillin, dosage 10ml, withdrawal 7 days',
          'Gave 5ml of Oxytetracycline to Livestock #123, 14 days withdrawal',
          'Treatment for COW-505 successful using Paracetamol 2ml',
        ],
      ),
    );

    if (result != null && result.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Processing with AI...'), duration: Duration(seconds: 1)),
      );

      try {
        final data = await ref.read(insightRepositoryProvider).parseVoice(
          transcript: result,
          formType: 'health',
        );

        if (mounted) {
          setState(() {
            // 1. Resolve Livestock
            if (data.containsKey('livestock')) {
              try {
                final tagOrId = data['livestock'].toString();
                final spoken = tagOrId.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
                final spokenNoZeros = spoken.replaceAll('0', '');
                final livestockList = ref.read(livestockListProvider).valueOrNull;
                if (livestockList != null) {
                  final animal = livestockList.firstWhere(
                    (a) {
                      final tag = a.tagId.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
                      final tagNoZeros = tag.replaceAll('0', '');
                      return tag == spoken || 
                             tagNoZeros == spokenNoZeros ||
                             a.id.toString() == tagOrId || 
                             spoken.contains(tag) || 
                             tag.contains(spoken);
                    },
                  );
                  _selectedLivestockId = animal.id;
                }
              } catch (_) {}
            }

            // 2. Resolve Drug & Dosage
            if (data.containsKey('amu_details')) {
              final amu = data['amu_details'] as Map<String, dynamic>?;
              if (amu != null) {
                if (amu.containsKey('drug')) {
                  final drugName = amu['drug'].toString().toLowerCase();
                  if (_drugCatalog.isNotEmpty) {
                    try {
                      final drug = _drugCatalog.firstWhere(
                        (d) => d.name.toLowerCase() == drugName || 
                               d.name.toLowerCase().contains(drugName) || 
                               drugName.contains(d.name.toLowerCase()),
                      );
                      _selectedDrugName = drug.name;
                    } catch (_) {}
                  }
                }
                if (amu.containsKey('dosage')) {
                  _dosageController.text = amu['dosage'].toString();
                }
                if (amu.containsKey('withdrawal_period')) {
                  _withdrawalPeriodController.text = amu['withdrawal_period'].toString();
                }
              }
            }
          });

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('AI data applied!'), backgroundColor: Color(0xFF10B981)),
          );
        }
      } catch (e) {
        if (mounted) {
           ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('AI parsing failed: $e'), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedLivestockId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select livestock')));
      return;
    }
    if (_selectedDrugName == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a drug')));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final selectedDrug = _drugCatalog.firstWhere((d) => d.name == _selectedDrugName);
      
      // 1. Create a HealthRecord first (Required parent for AMU record)
      final healthRequest = CreateHealthRecordRequest(
        livestockId: _selectedLivestockId!,
        eventType: 'treatment',
        eventDate: DateTime.now(),
        diagnosis: 'Treatment', // Internal required-ish field
        notes: 'Added via AMU Monitoring form',
      );
      
      final hr = await ref.read(healthRepositoryProvider).createHealthRecord(healthRequest);

      // 2. Create the DrugUsage (AMU) record linked to the new HealthRecord
      final drugRequest = CreateDrugUsageRequest(
        livestockId: _selectedLivestockId!,
        drugName: selectedDrug.name,
        drugId: selectedDrug.id,
        dosage: double.tryParse(_dosageController.text) ?? 0.0,
        startDate: DateTime.now(),
        withdrawalPeriod: int.tryParse(_withdrawalPeriodController.text) ?? 0,
        healthRecordId: hr.id, // Linking to the parent record
        reason: 'Treatment',
      );

      await ref.read(drugRepositoryProvider).createDrugRecord(drugRequest);
      
      if (mounted) {
        widget.onSaved();
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Treatment added successfully!'), backgroundColor: FarmColors.success),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final livestockAsync = ref.watch(livestockListProvider);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Container(
        width: double.infinity,
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width > 600 ? 500 : MediaQuery.of(context).size.width * 0.9,
          maxHeight: MediaQuery.of(context).size.height * 0.85, 
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9))),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Add AMU Treatment',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    onPressed: _showVoiceInput,
                    icon: const Icon(Icons.mic, color: Color(0xFF10B981)),
                    tooltip: 'Voice Input',
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: Color(0xFF94A3B8)),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),

            // Info Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              color: const Color(0xFFF0F9FF), // Light blue bg
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline, color: Color(0xFF0284C7), size: 18),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Record usage for compliance & withdrawal.',
                      style: TextStyle(color: Color(0xFF0C4A6E), fontSize: 12, height: 1.3),
                    ),
                  ),
                ],
              ),
            ),

            // Form Content
            Expanded( // Changed from Flexible to Expanded as per instruction
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Select Livestock
                      Text('Select Livestock *', style: _labelStyle),
                      const SizedBox(height: 8),
                      livestockAsync.when(
                        data: (livestockList) => DropdownButtonFormField<int>(
                          value: _selectedLivestockId,
                          decoration: _inputDecoration('Select an animal'),
                          isExpanded: true, // Prevents overflow
                          items: livestockList.isEmpty 
                            ? [] 
                            : livestockList.map((animal) {
                                final species = animal.species.toUpperCase();
                                final tag = animal.tagId;
                                final display = tag.toUpperCase().contains(species) ? tag : '$species #$tag';
                                return DropdownMenuItem<int>(
                                  value: animal.id, 
                                  child: Text(
                                    display,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                );
                              }).toList(),
                          onChanged: (val) => setState(() => _selectedLivestockId = val),
                          validator: (val) => val == null ? 'Required' : null,
                        ),
                        loading: () => const LinearProgressIndicator(),
                        error: (err, stack) => Text('Error loading livestock', style: const TextStyle(color: Colors.red)),
                      ),
                      const SizedBox(height: 16),

                      // 2. Select Drug
                      Text('Select Drug *', style: _labelStyle),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: _selectedDrugName,
                        decoration: _inputDecoration('Select a drug'),
                        isExpanded: true, // Prevents overflow
                        items: _drugCatalog.map((drug) {
                          return DropdownMenuItem(
                            value: drug.name,
                            child: Text(drug.name, overflow: TextOverflow.ellipsis),
                          );
                        }).toList(),
                        onChanged: (val) => setState(() => _selectedDrugName = val),
                        validator: (val) => val == null ? 'Required' : null,
                        hint: _loadingCatalog ? const Text('Loading...') : null,
                      ),
                      const SizedBox(height: 16),

                      // 3. Dosage & Withdrawal Row
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Dosage *', style: _labelStyle),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: _dosageController,
                                  decoration: _inputDecoration('e.g. 10mg'),
                                  keyboardType: TextInputType.number,
                                  validator: (val) => val == null || val.isEmpty ? 'Req.' : null,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Withdrawal *', style: _labelStyle),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: _withdrawalPeriodController,
                                  decoration: _inputDecoration('Days').copyWith(
                                    suffixIcon: Container(
                                      margin: const EdgeInsets.only(right: 4),
                                      child: SizedBox(
                                        height: 36, // Constrain height for Column
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Expanded(
                                              child: InkWell(
                                                onTap: () {
                                                  int val = int.tryParse(_withdrawalPeriodController.text) ?? 0;
                                                  _withdrawalPeriodController.text = (val + 1).toString();
                                                },
                                                child: const Icon(Icons.arrow_drop_up, size: 18, color: Color(0xFF64748B)),
                                              ),
                                            ),
                                            Expanded(
                                              child: InkWell(
                                                onTap: () {
                                                  int val = int.tryParse(_withdrawalPeriodController.text) ?? 0;
                                                  if (val > 0) {
                                                    _withdrawalPeriodController.text = (val - 1).toString();
                                                  }
                                                },
                                                child: const Icon(Icons.arrow_drop_down, size: 18, color: Color(0xFF64748B)),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  keyboardType: TextInputType.number,
                                  validator: (val) => val == null || val.isEmpty ? 'Req.' : null,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Footer Actions
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                   TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF64748B),
                    ),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF10B981), // Emerald Green
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      elevation: 0,
                    ),
                    child: _isLoading
                        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Text('Add', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  TextStyle get _labelStyle => const TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: Color(0xFF475569),
  );

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF10B981), width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    );
  }
}
// Provider kept as is below in file if existing.


// Simple provider for convenience if we wanted to use Ref.watch, but we are using repo directly.
