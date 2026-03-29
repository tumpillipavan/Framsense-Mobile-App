import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../models/yield_model.dart';
import '../../../../shared/providers/repository_providers.dart';
import '../../../../theme/app_theme.dart';
import '../../../voice_demo/presentation/widgets/voice_input_dialog.dart';

class YieldRecordForm extends ConsumerStatefulWidget {
  final VoidCallback onSaved;

  const YieldRecordForm({super.key, required this.onSaved});

  @override
  ConsumerState<YieldRecordForm> createState() => _YieldRecordFormState();
}

class _YieldRecordFormState extends ConsumerState<YieldRecordForm> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  int? _selectedLivestockId;
  final _quantityController = TextEditingController();
  final _unitController = TextEditingController();
  
  String _selectedYieldType = 'Milk';
  final List<String> _yieldTypes = ['Milk', 'Eggs', 'Meat', 'Wool', 'Manure', 'Other'];

  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    // Start with empty unit field as per user request
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _unitController.dispose();
    super.dispose();
  }

  Future<void> _handleVoiceInput() async {
    final result = await showDialog<String>(
      context: context,
      builder: (context) => const VoiceInputDialog(
        title: 'Voice Yield Recording',
        subtitle: 'Speak naturally about the yield production, animal, quantity, and quality.',
        examples: [
          'COW-001 produced 15 liters of milk today, grade A quality, excellent yield',
          'CHICKEN-789 laid 8 eggs, grade A quality, good production',
          'GOAT-123 milk yield 3 liters, grade B quality, normal production',
          'Collected 12kg of wool from SHEEP-005, high quality',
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
          formType: 'yield_record',
        );

        if (mounted) {
          setState(() {
            // 1. Match Livestock by Tag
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

            // 2. Yield Type
            if (data.containsKey('yield_type')) {
              final type = data['yield_type'].toString();
              if (_yieldTypes.any((t) => t.toLowerCase() == type.toLowerCase())) {
                 _selectedYieldType = _yieldTypes.firstWhere((t) => t.toLowerCase() == type.toLowerCase());
                 _updateUnitForType(_selectedYieldType);
              }
            }

            // 3. Quantity
            if (data.containsKey('quantity')) {
              _quantityController.text = data['quantity'].toString();
            }

            // 4. Unit
            if (data.containsKey('unit')) {
              _unitController.text = data['unit'].toString();
            }

            // 5. Date
            if (data.containsKey('date')) {
              try {
                _selectedDate = DateTime.parse(data['date'].toString());
              } catch (_) {}
            }
          });
          
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Form populated from voice input!'),
              backgroundColor: FarmColors.primaryGreen,
              duration: Duration(seconds: 2),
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

  void _updateUnitForType(String type) {
    String unit = '';
    switch (type.toLowerCase()) {
      case 'milk': unit = 'L'; break;
      case 'eggs': unit = 'Count'; break;
      case 'meat': unit = 'kg'; break;
      case 'wool': unit = 'kg'; break;
      case 'manure': unit = 'kg'; break;
      default: unit = 'unit'; break;
    }
    _unitController.text = unit;
  }

  void _incrementQuantity() {
    double current = double.tryParse(_quantityController.text) ?? 0;
    _quantityController.text = (current + 1).toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '');
  }

  void _decrementQuantity() {
    double current = double.tryParse(_quantityController.text) ?? 0; // Fixed: Use local calc, removed button UI earlier
    if (current > 0) {
      _quantityController.text = (current - 1).toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '');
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
      final request = CreateYieldRequest(
        livestockId: _selectedLivestockId!,
        yieldType: _selectedYieldType.toLowerCase(),
        quantity: double.parse(_quantityController.text),
        unit: _unitController.text,
        date: _selectedDate,
      );

      await ref.read(yieldRepositoryProvider).createYieldRecord(request);

      if (mounted) {
        widget.onSaved();
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Yield record added successfully'),
            backgroundColor: FarmColors.primaryGreen,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error adding record: $e'), backgroundColor: FarmColors.error),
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
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 650), // Prevent full screen height on large
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Record Yield',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: FarmColors.primaryGreen, width: 1.5),
                        color: Colors.white,
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.mic, color: FarmColors.primaryGreen, size: 20),
                        onPressed: _handleVoiceInput,
                        tooltip: 'Voice Input',
                        constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                        padding: EdgeInsets.zero,
                        splashRadius: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      splashRadius: 24,
                    ),
                  ],
                ),
              ],
            ),
            const Divider(height: 24),
            
            // Scrollable Content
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
                          isExpanded: true,
                          items: list.map((animal) {
                            final species = animal.species.toUpperCase();
                            final tag = animal.tagId;
                            final display = tag.toUpperCase().contains(species) ? tag : '$species #$tag';
                            return DropdownMenuItem(
                              value: animal.id,
                              child: Text(display, overflow: TextOverflow.ellipsis),
                            );
                          }).toList(),
                          onChanged: (val) => setState(() => _selectedLivestockId = val),
                        ),
                        loading: () => const SizedBox(
                          height: 50, 
                          child: Center(child: LinearProgressIndicator(minHeight: 2)),
                        ),
                        error: (err, _) => Text('Error: $err', style: const TextStyle(color: Colors.red)),
                      ),
                      const SizedBox(height: 16),

                      // Yield Type
                      const Text('Yield Type *', style: TextStyle(fontWeight: FontWeight.w500)),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: _selectedYieldType,
                        decoration: _inputDecoration('Select Type'),
                        items: _yieldTypes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                        onChanged: (val) {
                          setState(() {
                             _selectedYieldType = val!;
                             _updateUnitForType(val);
                          });
                        },
                      ),
                      const SizedBox(height: 16),

                      // Quantity Stepper
                      const Text('Quantity *', style: TextStyle(fontWeight: FontWeight.w500, color: FarmColors.primaryGreen)),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _quantityController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: _inputDecoration('Enter quantity (e.g. 10.5)'),
                        validator: (val) {
                          if (val == null || val.isEmpty) return 'Required';
                          if (double.tryParse(val) == null) return 'Invalid number';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Unit & Date Row
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Flexible(
                            flex: 2,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Unit *', style: TextStyle(fontWeight: FontWeight.w500, color: FarmColors.primaryGreen)),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: _unitController,
                                  decoration: _inputDecoration('').copyWith(
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: const BorderSide(color: FarmColors.primaryGreen, width: 1.5),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: const BorderSide(color: FarmColors.primaryGreen, width: 2),
                                    ),
                                  ),
                                  validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Flexible(
                            flex: 3,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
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
                                        Text(
                                          DateFormat('dd-MM-yyyy').format(_selectedDate),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const Icon(Icons.calendar_today, size: 18),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
            
            // Fixed Footer Button
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: FarmColors.primaryGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: _isLoading
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Record Yield', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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
      fillColor: Colors.white,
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
        borderSide: const BorderSide(color: FarmColors.primaryGreen, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }
}

// Temporary provider for livestock list to avoid dependency issues if not global yet
