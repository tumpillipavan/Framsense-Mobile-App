
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../theme/app_theme.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/providers/repository_providers.dart';
import '../../../../models/drug_catalog_model.dart';
import '../../../voice_demo/presentation/widgets/voice_input_dialog.dart';

class DrugFormScreen extends ConsumerStatefulWidget {
  const DrugFormScreen({super.key});

  @override
  ConsumerState<DrugFormScreen> createState() => _DrugFormScreenState();
}

class _DrugFormScreenState extends ConsumerState<DrugFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ingredientController = TextEditingController();
  final _unitController = TextEditingController();
  final _notesController = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _ingredientController.dispose();
    _unitController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _showVoiceInput() async {
    final result = await showDialog<String>(
      context: context,
      builder: (context) => const VoiceInputDialog(
        title: 'Voice Drug Catalog',
        subtitle: 'Enter drug details by voice. Mention the name, ingredient, and unit.',
        examples: [
          'Add a new drug called Penicillin, active ingredient is Benzylpenicillin, unit in ml',
          'New medicine Oxytetracycline, ingredient is Terramycin, unit per dose',
          'Catalog drug Paracetamol, active ingredient Acetaminophen, unit 500mg tablets',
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
          formType: 'drug',
        );

        if (mounted) {
          setState(() {
            if (data.containsKey('name')) _nameController.text = data['name'].toString();
            if (data.containsKey('active_ingredient')) _ingredientController.text = data['active_ingredient'].toString();
            if (data.containsKey('unit')) _unitController.text = data['unit'].toString();
            if (data.containsKey('notes')) _notesController.text = data['notes'].toString();
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Voice data applied! Check fields. Refine if needed.'), backgroundColor: FarmColors.success),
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
    
    setState(() => _isSaving = true);
    try {
      final request = CreateDrugCatalogItemRequest(
        name: _nameController.text,
        activeIngredient: _ingredientController.text.isNotEmpty ? _ingredientController.text : null,
        unit: _unitController.text.isNotEmpty ? _unitController.text : null,
        notes: _notesController.text.isNotEmpty ? _notesController.text : null,
      );

      await ref.read(drugRepositoryProvider).createDrugCatalogItem(request);
      
      if (mounted) {
        setState(() => _isSaving = false);
        context.pop(); 
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Drug added successfully!')));
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error saving drug: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Drug', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        flexibleSpace: Container(
           decoration: const BoxDecoration(
             gradient: LinearGradient(
               colors: [FarmColors.primaryGreen, FarmColors.accentGreen],
             ),
           ),
        ),
        actions: [
          IconButton(
            onPressed: _showVoiceInput, 
            icon: const Icon(Icons.mic),
            tooltip: 'Use Voice Input',
          ),
        ],
      ),
      body: Container(
        height: double.infinity,
         decoration: const BoxDecoration(
          gradient: LinearGradient(
             begin: Alignment.topCenter,
             end: Alignment.bottomCenter,
             colors: [Color(0xFFF5F7FA), Color(0xFFE4E9F2)],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                GlassCard(
                  opacity: 0.9,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(labelText: 'Name', border: OutlineInputBorder()),
                          validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _ingredientController,
                          decoration: const InputDecoration(labelText: 'Active Ingredient', border: OutlineInputBorder()),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _unitController,
                          decoration: const InputDecoration(labelText: 'Unit (e.g., mg, ml)', border: OutlineInputBorder()),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _notesController,
                          decoration: const InputDecoration(labelText: 'Notes', border: OutlineInputBorder()),
                          maxLines: 3,
                        ),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => context.pop(),
                                style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                                child: const Text('Cancel'),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: _isSaving ? null : _submit,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: FarmColors.primaryGreen,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                ),
                                child: _isSaving 
                                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) 
                                  : const Text('Save'),
                              ),
                            ),
                          ],
                        )
                      ],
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
}
