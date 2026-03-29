import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../../models/health_model.dart';
import '../../../../../shared/providers/repository_providers.dart';
import '../../../voice_demo/presentation/widgets/voice_input_dialog.dart';
import '../../../../../theme/app_theme.dart';

class HealthRecordForm extends ConsumerStatefulWidget {
  final VoidCallback onSaved;

  const HealthRecordForm({super.key, required this.onSaved});

  @override
  ConsumerState<HealthRecordForm> createState() => _HealthRecordFormState();
}

class _HealthRecordFormState extends ConsumerState<HealthRecordForm> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  // Form Fields
  int? _selectedLivestockId;
  String _selectedEventType = 'check-up';
  DateTime _selectedDate = DateTime.now();
  final _diagnosisController = TextEditingController();
  final _outcomeController = TextEditingController();
  final _notesController = TextEditingController();


  // Dropdown Data
  final List<String> _eventTypes = ['vaccination', 'sickness', 'check-up', 'treatment'];
  
  @override
  void dispose() {
    _diagnosisController.dispose();
    _outcomeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _showVoiceInput() async {
    final result = await showDialog<String>(
      context: context,
      builder: (context) => const VoiceInputDialog(
        title: 'Voice Health Record',
        subtitle: 'Speak health details naturally. Mention the animal tag and the event.',
        examples: [
          'COW-001 has a dry cough and looks weak, possible sickness',
          'Vaccinated COW-102 for Foot and Mouth disease today',
          'Animal COW-005 is recovering well from the infection',
          'Treatment for COW-001 was successful, animal is active now',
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

        // 1. Resolve Livestock
        if (data.containsKey('livestock')) {
          try {
            final tagOrId = data['livestock'].toString();
            final spoken = tagOrId.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
            final spokenNoZeros = spoken.replaceAll('0', '');
            final list = await ref.read(livestockListProvider.future);
            final animal = list.firstWhere(
              (a) {
                final tag = a.tagId.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
                final tagNoZeros = tag.replaceAll('0', '');
                return tag == spoken || 
                       tagNoZeros == spokenNoZeros ||
                       a.id.toString() == tagOrId || 
                       spoken.contains(tag) || 
                       tag.contains(spoken);
              },
              orElse: () => list.first,
            );
            debugPrint('Resolved livestock: ${animal.tagId} (Original input: $tagOrId)');
            if (mounted) setState(() => _selectedLivestockId = animal.id);
          } catch (e) {
            debugPrint('Error matching livestock: $e');
          }
        }

        // 2. Map Fields
        if (mounted) {
          debugPrint('Applying parsed data to HealthRecordForm: $data');
          setState(() {
            if (data.containsKey('event_type')) {
               final type = data['event_type'].toString().toLowerCase();
               debugPrint('Mapped event_type: $type');
               if (_eventTypes.contains(type)) _selectedEventType = type;
            }
            
            if (data.containsKey('diagnosis')) {
              debugPrint('Mapped diagnosis: ${data['diagnosis']}');
              _diagnosisController.text = data['diagnosis'].toString();
            }

            String notes = data['notes']?.toString() ?? '';
            if (data.containsKey('event_date')) {
              try {
                _selectedDate = DateTime.parse(data['event_date'].toString());
                debugPrint('Mapped date: $_selectedDate');
              } catch (_) {}
            }
            
            if (notes.isNotEmpty) {
              debugPrint('Mapped notes: $notes');
              _notesController.text = notes;
            } else if (result.isNotEmpty && _notesController.text.isEmpty) {
              // Fallback: if AI didn't return notes, but we have a transcript and field is empty
              debugPrint('Fallback: Using full transcript as notes');
              _notesController.text = result;
            }
            
            if (data.containsKey('treatment_outcome')) {
              debugPrint('Mapped outcome: ${data['treatment_outcome']}');
              _outcomeController.text = data['treatment_outcome'].toString();
            }
          });

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Voice data applied! Please review fields.'), 
              backgroundColor: Color(0xFF10B981)
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('AI parsing failed: $e'), backgroundColor: FarmColors.error),
          );
        }
      }
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedLivestockId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an animal')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final isTreatment = _selectedEventType == 'treatment' || _selectedEventType == 'sickness';

      final request = CreateHealthRecordRequest(
        livestockId: _selectedLivestockId!,
        eventType: _selectedEventType,
        eventDate: _selectedDate,
        diagnosis: _diagnosisController.text.isEmpty ? null : _diagnosisController.text,
        treatmentOutcome: _outcomeController.text.isEmpty ? null : _outcomeController.text,
        notes: _notesController.text.isEmpty ? null : _notesController.text,
        amuRecords: isTreatment 
          ? [
              {
                'drug': null,
                'dosage': '1.0',
                'withdrawal_period': 7, // Default 7-day withdrawal for dashboard tracking
              }
            ]
          : [],
      );

      await ref.read(healthRepositoryProvider).createHealthRecord(request);
      
      if (mounted) {
        widget.onSaved();
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Health record added successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error adding record: $e')),
        );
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
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: const Text(
                    'New Record',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      onPressed: _showVoiceInput,
                      icon: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: Color(0xFF10B981), // Emerald Green
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.mic, color: Colors.white, size: 20),
                      ),
                      tooltip: 'Voice Input',
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ],
            ),
            const Divider(),
            Flexible(
              child: SingleChildScrollView(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Livestock Dropdown
                      const Text('Livestock *', style: TextStyle(fontWeight: FontWeight.w500)),
                      const SizedBox(height: 8),
                      livestockAsync.when(
                        data: (list) => DropdownButtonFormField<int>(
                          value: _selectedLivestockId,
                          decoration: _inputDecoration('Select Animal'),
                          items: list.map((animal) {
                            final species = animal.species.toUpperCase();
                            final tag = animal.tagId;
                            final display = tag.toUpperCase().contains(species) ? tag : '$species #$tag';
                            return DropdownMenuItem(
                              value: animal.id,
                              child: Text(display),
                            );
                          }).toList(),
                          onChanged: (val) => setState(() => _selectedLivestockId = val),
                        ),
                        loading: () => const LinearProgressIndicator(),
                        error: (err, _) => Text('Error: $err', style: const TextStyle(color: Colors.red)),
                      ),
                      const SizedBox(height: 16),

                      // Event Type Dropdown
                      const Text('Event Type *', style: TextStyle(fontWeight: FontWeight.w500)),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: _selectedEventType,
                        decoration: _inputDecoration('Select Event Type'),
                        items: _eventTypes.map((type) => DropdownMenuItem(
                          value: type,
                          child: Text(type.toUpperCase()),
                        )).toList(),
                        onChanged: (val) => setState(() => _selectedEventType = val!),
                      ),
                      const SizedBox(height: 16),

                      // Date Picker
                      const Text('Date *', style: TextStyle(fontWeight: FontWeight.w500)),
                      const SizedBox(height: 8),
                      InkWell(
                        onTap: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: _selectedDate,
                            firstDate: DateTime(2020),
                            lastDate: DateTime.now(),
                          );
                          if (date != null) setState(() => _selectedDate = date);
                        },
                        child: InputDecorator(
                          decoration: _inputDecoration(''),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(DateFormat('dd-MM-yyyy').format(_selectedDate)),
                              const Icon(Icons.calendar_today, size: 18),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),





                      // Diagnosis & Outcome
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Diagnosis', style: TextStyle(fontWeight: FontWeight.w500)),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: _diagnosisController,
                                  decoration: _inputDecoration('Optional'),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Outcome', style: TextStyle(fontWeight: FontWeight.w500)),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: _outcomeController,
                                  decoration: _inputDecoration('Optional'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Notes
                      const Text('Notes', style: TextStyle(fontWeight: FontWeight.w500)),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _notesController,
                        decoration: _inputDecoration('Any additional details...'),
                        maxLines: 3,
                      ),
                      const SizedBox(height: 24),

                      // Submit Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFEF4444),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: _isLoading
                              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                              : const Text('Save Record', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.grey[50],
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey[300]!),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey[300]!),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }
}

