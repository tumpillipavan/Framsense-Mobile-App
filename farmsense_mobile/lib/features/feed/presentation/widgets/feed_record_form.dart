import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../../core/constants/app_constants.dart';
import '../../../../../models/feed_model.dart';
import '../../../../../models/feed_catalog_model.dart';
import '../../../../../models/livestock_model.dart';
import '../../../../../shared/providers/repository_providers.dart';
import '../../../../theme/app_theme.dart';
import '../../../voice_demo/presentation/widgets/voice_input_dialog.dart';

class FeedRecordForm extends ConsumerStatefulWidget {
  final VoidCallback onSaved;

  const FeedRecordForm({super.key, required this.onSaved});

  @override
  ConsumerState<FeedRecordForm> createState() => _FeedRecordFormState();
}

class _FeedRecordFormState extends ConsumerState<FeedRecordForm> {
  final _formKey = GlobalKey<FormState>();
  
  // Fields
  int? _selectedLivestockId;
  String _feedType = '';
  final _feedTypeController = TextEditingController();
  int? _selectedFeedCatalogId;
  DateTime _date = DateTime.now();
  final _quantityController = TextEditingController();
  final _priceController = TextEditingController();
  
  // Data State
  bool _isFetchingData = false;
  bool _isSubmitting = false;
  List<Livestock> _livestockList = [];
  List<FeedCatalogItem> _feedCatalog = [];

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() => _isFetchingData = true);
    try {
      final livestockRepo = ref.read(livestockRepositoryProvider);
      final feedRepo = ref.read(feedRepositoryProvider);

      final livestock = await livestockRepo.getAllLivestock();
      final feedCatalog = await feedRepo.getFeedCatalog();

      if (mounted) {
        setState(() {
          _livestockList = livestock;
          _feedCatalog = feedCatalog;
          _isFetchingData = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isFetchingData = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading data: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _feedTypeController.dispose();
    _quantityController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _handleVoiceInput() async {
    final result = await showDialog<String>(
      context: context,
      builder: (context) => const VoiceInputDialog(
        title: 'Voice Feed Record',
        subtitle: 'Describe the feed transaction. Mention the animal, feed type, and quantity.',
        examples: [
          'Feed COW-001 with 5kg of Corn Silage today',
          'Gave PIG-789 2kg of Starter Feed, price 45 per kg',
          'Record 10kg of hay for SHEEP-101 in the morning',
          'Livestock COW-505 consumed 15kg of mixed grain',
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
          formType: 'feed_record',
        );

        if (mounted) {
          setState(() {
            // 1. Auto-select livestock
            if (data.containsKey('livestock')) {
              try {
                final tagOrId = data['livestock'].toString();
                final spoken = tagOrId.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
                final spokenNoZeros = spoken.replaceAll('0', '');
                if (_livestockList.isNotEmpty) {
                  final animal = _livestockList.firstWhere(
                    (l) {
                      final tag = l.tagId.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
                      final tagNoZeros = tag.replaceAll('0', '');
                      return tag == spoken || 
                             tagNoZeros == spokenNoZeros ||
                             l.id.toString() == tagOrId || 
                             spoken.contains(tag) || 
                             tag.contains(spoken);
                    },
                  );
                  _selectedLivestockId = animal.id;
                  debugPrint('Resolved livestock: ${animal.tagId} (Original input: $tagOrId)');
                }
              } catch (_) {
                debugPrint('Livestock matching failed for ${data['livestock']}');
              }
            }

            // 2. Feed Type
            if (data.containsKey('feed')) {
              String parsedFeed = data['feed'].toString();
              _feedTypeController.text = parsedFeed;
              _feedType = parsedFeed;
              
              // Try to match with catalog
              try {
                 final catalogItem = _feedCatalog.firstWhere(
                    (item) => item.name.toLowerCase() == parsedFeed.toLowerCase(),
                 );
                 _selectedFeedCatalogId = catalogItem.id;
                 if (catalogItem.costPerKg != null) {
                    _priceController.text = catalogItem.costPerKg.toString();
                 }
              } catch (_) {
                 _selectedFeedCatalogId = null;
              }
            } else if (data.containsKey('feed_type')) {
              String parsedType = data['feed_type'].toString();
              _feedTypeController.text = parsedType;
              _feedType = parsedType;
            }

            // 3. Quantity
            if (data.containsKey('quantity_kg')) {
              _quantityController.text = data['quantity_kg'].toString();
            } else if (data.containsKey('quantity')) {
              _quantityController.text = data['quantity'].toString();
            }

            // 4. Date
            if (data.containsKey('date')) {
              try {
                _date = DateTime.parse(data['date'].toString());
              } catch (_) {}
            }
          });

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Voice data applied!'),
              backgroundColor: Color(0xFF10B981),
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
        const SnackBar(content: Text('Please select livestock')),
      );
      return;
    }

    _formKey.currentState!.save();
    setState(() => _isSubmitting = true);

    try {
      final request = CreateFeedRequest(
        livestockId: _selectedLivestockId!,
        feedType: _feedTypeController.text,
        feedId: _selectedFeedCatalogId,
        quantityKg: double.parse(_quantityController.text),
        pricePerKg: _priceController.text.isNotEmpty 
            ? double.parse(_priceController.text) 
            : null,
        date: _date,
      );

      await ref.read(feedRepositoryProvider).createFeedRecord(request);

      if (mounted) {
        Navigator.of(context).pop();
        widget.onSaved();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Feed record added successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error adding record: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24), // Add padding around dialog
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: _isFetchingData 
          ? const SizedBox(
              height: 200,
              child: Center(child: CircularProgressIndicator()),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24), // Padding inside scroll view to avoid overflow
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text(
                          'Record Feeding',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(Icons.mic, color: Color(0xFF10B981)),
                          onPressed: _handleVoiceInput,
                          tooltip: 'Voice Input',
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.of(context).pop(),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Livestock Selection
                    DropdownButtonFormField<int>(
                      value: _selectedLivestockId,
                      decoration: _inputDecoration('Select Livestock', Icons.pets),
                      isExpanded: true,
                      items: _livestockList.map((animal) {
                        return DropdownMenuItem(
                          value: animal.id,
                          child: Text(
                            '${animal.tagId} (${animal.species})',
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (val) => setState(() => _selectedLivestockId = val),
                      validator: (val) => val == null ? 'Required' : null,
                    ),
                    const SizedBox(height: 12),

                    // Feed Type (Text Input - Required)
                    TextFormField(
                      controller: _feedTypeController,
                      decoration: _inputDecoration('Feed Type', Icons.grass),
                      validator: (val) => (val == null || val.trim().isEmpty) ? 'Required' : null,
                      onChanged: (val) => _feedType = val,
                    ),
                    const SizedBox(height: 12),

                    // Feed Catalog (Dropdown - Optional)
                    DropdownButtonFormField<int>(
                      value: _selectedFeedCatalogId,
                      decoration: _inputDecoration('Use Catalog', Icons.list)
                          .copyWith(
                            helperText: "Details auto-filled",
                            helperStyle: const TextStyle(fontSize: 11),
                          ),
                      items: _feedCatalog.map((item) {
                          return DropdownMenuItem(
                            value: item.id,
                            child: Text(item.name),
                          );
                        }).toList(),
                      onChanged: (val) {
                          setState(() {
                             _selectedFeedCatalogId = val;
                             if (val != null) {
                                final item = _feedCatalog.firstWhere((e) => e.id == val);
                                _feedTypeController.text = item.name;
                                _feedType = item.name;
                                if (item.costPerKg != null) {
                                   _priceController.text = item.costPerKg.toString();
                                }
                             }
                          });
                      },
                    ),
                    const SizedBox(height: 8), // Reduced spacing because of helperText

                    // Quantity
                    TextFormField(
                      controller: _quantityController,
                      decoration: _inputDecoration('Quantity (kg)', Icons.scale),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: (val) {
                        if (val == null || val.isEmpty) return 'Required';
                        if (double.tryParse(val) == null) return 'Invalid number';
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),

                    // Price Per Kg
                    TextFormField(
                      controller: _priceController,
                      decoration: _inputDecoration('Price / kg', Icons.attach_money),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    ),
                    const SizedBox(height: 12),

                    // Date Picker
                    TextFormField(
                      controller: TextEditingController(text: DateFormat('dd-MM-yyyy').format(_date)),
                      decoration: _inputDecoration('Date *', null).copyWith(
                        suffixIcon: const Icon(Icons.calendar_today, color: Color(0xFF94A3B8), size: 20),
                      ),
                      readOnly: true,
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _date,
                          firstDate: DateTime(2020),
                          lastDate: DateTime.now(),
                        );
                        if (picked != null) {
                          setState(() => _date = picked);
                        }
                      },
                    ),
                    const SizedBox(height: 20),

                    // Submit Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isSubmitting ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF10B981),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                        child: _isSubmitting
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                              )
                            : const Text(
                                'Save Record',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData? icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: icon != null ? Icon(icon, color: const Color(0xFF94A3B8)) : null,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );
  }
}
