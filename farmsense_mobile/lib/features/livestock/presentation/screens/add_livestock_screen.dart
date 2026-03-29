import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../models/livestock_model.dart';
import '../../../../theme/app_theme.dart';
import '../../../../shared/providers/repository_providers.dart';

/// Add/Edit Livestock Screen
class AddLivestockScreen extends ConsumerStatefulWidget {
  final int? livestockId;

  const AddLivestockScreen({super.key, this.livestockId});

  @override
  ConsumerState<AddLivestockScreen> createState() => _AddLivestockScreenState();
}

class _AddLivestockScreenState extends ConsumerState<AddLivestockScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _tagIdController;
  late TextEditingController _breedController;
  late TextEditingController _ageController;
  late TextEditingController _weightController;
  late TextEditingController _notesController;
  late TextEditingController _dateController;

  late String _selectedHealthStatus;
  late String _selectedSpecies;
  late String _selectedGender;
  late bool _isVaccinated;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _tagIdController = TextEditingController();
    _breedController = TextEditingController();
    _ageController = TextEditingController();
    _weightController = TextEditingController();
    _notesController = TextEditingController();
    _dateController = TextEditingController();

    _selectedHealthStatus = HealthStatus.healthy.name;
    _selectedSpecies = 'cow';
    _selectedGender = 'F';
    _isVaccinated = true;
    _selectedDate = DateTime.now();

    // If editing, load livestock data
    if (widget.livestockId != null) {
      _loadLivestockData();
    }
  }

  Future<void> _loadLivestockData() async {
    try {
      final livestock = await ref
          .read(livestockRepositoryProvider)
          .getLivestockById(widget.livestockId!);

      setState(() {
        _tagIdController.text = livestock.tagId;
        _breedController.text = livestock.breed;
        _ageController.text = livestock.age.toString();
        _weightController.text = livestock.weight.toString();
        _notesController.text = livestock.notes ?? '';
        
        _selectedHealthStatus = livestock.healthStatus.name;
        _selectedSpecies = livestock.species.toLowerCase();
        _selectedGender = livestock.gender == 'Female' || livestock.gender == 'F' ? 'F' : 'M'; // Simple check, adapt as needed
        _isVaccinated = livestock.isVaccinated;
        _selectedDate = livestock.dateOfBirth;
        _dateController.text = _selectedDate.toString().split(' ')[0];
      });
    } catch (e) {
      debugPrint('Error loading livestock data: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load livestock data: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _tagIdController.dispose();
    _breedController.dispose();
    _ageController.dispose();
    _weightController.dispose();
    _notesController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _dateController.text = picked.toString().split(' ')[0];
      });
    }
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      // Disable button or show loading indicator if you add a state variable
    });

    try {
      final request = CreateLivestockRequest(
        tagId: _tagIdController.text,
        breed: _breedController.text,
        species: _selectedSpecies,
        gender: _selectedGender,
        age: int.parse(_ageController.text),
        weight: double.parse(_weightController.text),
        healthStatus: _selectedHealthStatus,
        isVaccinated: _isVaccinated,
        dateOfBirth: _selectedDate,
        notes: _notesController.text.isEmpty ? null : _notesController.text,
      );

      if (widget.livestockId == null) {
        await ref.read(livestockRepositoryProvider).createLivestock(request);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Livestock added successfully!')),
          );
        }
      } else {
        await ref.read(livestockRepositoryProvider).updateLivestock(widget.livestockId!, request);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Livestock updated successfully!')),
          );
        }
      }

      if (mounted) {
        context.pop(true); // Return true to indicate success/refresh needed
      }
    } catch (e) {
      debugPrint('Error saving livestock: $e');
      if (e is DioException) {
         debugPrint('DioError Data: ${e.response?.data}');
      }
      if (mounted) {
        String errorMessage = 'Error saving livestock';
        if (e is DioException && e.response?.data != null) {
          final data = e.response?.data;
          if (data is Map<String, dynamic>) {
            final messages = <String>[];
            data.forEach((key, value) {
              if (value is List) {
                messages.add('$key: ${value.join(", ")}');
              } else {
                messages.add('$key: $value');
              }
            });
            if (messages.isNotEmpty) {
              errorMessage = messages.join('\n');
            }
          } else {
             errorMessage = data.toString();
          }
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMessage)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: widget.livestockId == null ? 'Add Livestock' : 'Edit Livestock',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tag ID
              CustomTextField(
                label: 'Tag ID *',
                controller: _tagIdController,
                prefixIcon: const Icon(Icons.tag),
                validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
              ),
              const SizedBox(height: 20),

              // Species
              Text('Species', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  border: Border.all(color: FarmColors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedSpecies,
                    isExpanded: true,
                    icon: const Icon(Icons.arrow_drop_down),
                    items: ['cow', 'buffalo', 'goat', 'sheep', 'pig', 'chicken']
                        .map((s) => DropdownMenuItem(
                              value: s,
                              child: Text(s[0].toUpperCase() + s.substring(1)), // Capitalize
                            ))
                        .toList(),
                    onChanged: (val) => setState(() => _selectedSpecies = val!),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Breed
              CustomTextField(
                label: 'Breed *',
                hint: 'e.g. Holstein',
                helperText: 'Enter breed name',
                controller: _breedController,
                prefixIcon: const Icon(Icons.pets),
                validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
              ),
              const SizedBox(height: 20),

              // Gender
              Text('Gender', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  border: Border.all(color: FarmColors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedGender,
                    isExpanded: true,
                    items: [
                      DropdownMenuItem(value: 'M', child: Text('Male')),
                      DropdownMenuItem(value: 'F', child: Text('Female')),
                    ],
                    onChanged: (val) => setState(() => _selectedGender = val!),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Date of Birth
              GestureDetector(
                onTap: () => _selectDate(context),
                child: AbsorbPointer(
                  child: CustomTextField(
                    label: 'Date of Birth *',
                    controller: _dateController,
                    prefixIcon: const Icon(Icons.calendar_today),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Health Status
              Text(
                'Health Status',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  border: Border.all(color: FarmColors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedHealthStatus,
                    isExpanded: true,
                    items: HealthStatus.values
                        .map((s) => DropdownMenuItem(value: s.name, child: Text(s.displayName)))
                        .toList(),
                    onChanged: (val) => setState(() => _selectedHealthStatus = val!),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Weight
              CustomTextField(
                label: 'Weight (kg)',
                controller: _weightController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                prefixIcon: const Icon(Icons.scale),
                validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
              ),
              const SizedBox(height: 20),
              
              // Age (Calculated usually, but keeping field for now)
              CustomTextField(
                label: 'Age (months)',
                controller: _ageController,
                keyboardType: TextInputType.number,
                prefixIcon: const Icon(Icons.timelapse),
              ),
              const SizedBox(height: 20),

              // Vaccination
              CheckboxListTile(
                title: const Text('Vaccinated'),
                value: _isVaccinated,
                onChanged: (value) {
                  setState(() {
                    _isVaccinated = value ?? true;
                  });
                },
                activeColor: FarmColors.primaryGreen,
              ),
              const SizedBox(height: 20),

              // Notes
              CustomTextField(
                label: 'Notes (Optional)',
                controller: _notesController,
                maxLines: 4,
                prefixIcon: const Icon(Icons.note),
              ),
              const SizedBox(height: 32),

              // Save button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _handleSave,
                  child: const Text('Save Livestock'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
