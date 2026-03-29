import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/providers/repository_providers.dart';
import '../../../../theme/app_theme.dart';
import '../../../../models/feed_catalog_model.dart';
import '../../../voice_demo/presentation/widgets/voice_input_dialog.dart';

class FeedCatalogForm extends ConsumerStatefulWidget {
  final VoidCallback onSaved;
  const FeedCatalogForm({super.key, required this.onSaved});

  @override
  ConsumerState<FeedCatalogForm> createState() => _FeedCatalogFormState();
}

class _FeedCatalogFormState extends ConsumerState<FeedCatalogForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _costController = TextEditingController();
  final _notesController = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _costController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _handleVoiceInput() async {
    final result = await showDialog<String>(
      context: context,
      builder: (context) => const VoiceInputDialog(
        title: 'Voice Feed Catalog',
        subtitle: 'Add a feed item to your catalog by voice. Mention name and cost.',
        examples: [
          'Register a new feed type called Alfalfa Hay, cost is 12.5 per kg',
          'Add Corn Silage to catalog, price 8.0 per kg, high protein content',
          'New feed item Soybean Meal, cost 22 per kg, for nursery pigs',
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
          formType: 'feed',
        );

        if (mounted) {
          setState(() {
            if (data.containsKey('name')) {
              _nameController.text = data['name'].toString();
            }
            if (data.containsKey('cost_per_kg')) {
              _costController.text = data['cost_per_kg'].toString();
            }
            if (data.containsKey('notes')) {
              _notesController.text = data['notes'].toString();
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

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      final repo = ref.read(feedRepositoryProvider);
      final request = CreateFeedCatalogItemRequest(
        name: _nameController.text.trim(),
        costPerKg: double.tryParse(_costController.text),
        notes: _notesController.text.trim(),
      );

      await repo.createFeedCatalogItem(request);
      
      if (mounted) {
        widget.onSaved();
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Feed added to catalog')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('Add Feed', style: TextStyle(fontWeight: FontWeight.bold)),
          IconButton(
            icon: const Icon(Icons.mic, color: FarmColors.success),
            onPressed: _handleVoiceInput,
            tooltip: 'Use voice input to fill the form',
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  hintText: 'e.g. Maize, Hay, Silage',
                ),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _costController,
                decoration: const InputDecoration(
                  labelText: 'Cost per kg (optional)',
                  prefixText: '\$ ',
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Notes',
                ),
                maxLines: 3,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _isSaving ? null : _save,
          style: ElevatedButton.styleFrom(
            backgroundColor: FarmColors.success,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
          child: _isSaving
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
              : const Text('Save'),
        ),
      ],
    );
  }
}
