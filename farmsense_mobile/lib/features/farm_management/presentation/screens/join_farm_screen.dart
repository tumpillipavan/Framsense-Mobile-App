import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../theme/app_theme.dart';
import '../../domain/farm_management_notifier.dart';

class JoinFarmScreen extends ConsumerStatefulWidget {
  const JoinFarmScreen({super.key});

  @override
  ConsumerState<JoinFarmScreen> createState() => _JoinFarmScreenState();
}

class _JoinFarmScreenState extends ConsumerState<JoinFarmScreen> {
  final _codeController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  void _handleJoin() async {
    if (!_formKey.currentState!.validate()) return;

    final notifier = ref.read(joinFarmProvider.notifier);
    try {
      await notifier.joinFarm(_codeController.text);
      
      if (mounted) {
        final state = ref.read(joinFarmProvider);
        
        if (state.hasError) {
             ScaffoldMessenger.of(context).showSnackBar(
               SnackBar(
                 content: Text('Error: ${state.error}'),
                 backgroundColor: FarmColors.error,
               ),
             );
        } else {
            state.whenData((data) {
               // Handle explicit success or message-based success (from 400/500 handlers)
               if (data != null) {
                  final isSuccess = data['success'] == true;
                  final message = data['message'] ?? (isSuccess ? 'Successfully joined!' : null);
                  
                  if (isSuccess || message != null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(message ?? 'Request sent successfully!'),
                          backgroundColor: FarmColors.success,
                        ),
                      );
                      context.pop(); // Go back
                  }
               }
            });
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to join: ${e.toString()}'),
            backgroundColor: FarmColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(joinFarmProvider);
    final isLoading = state.isLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Join Farm'),
        backgroundColor: FarmColors.primaryGreen,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Enter the Farm Code provided by your employer to join their farm team.',
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _codeController,
                decoration: const InputDecoration(
                  labelText: 'Farm Code',
                  hintText: 'e.g. FARM123',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.vpn_key),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a code';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: isLoading ? null : _handleJoin,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: FarmColors.primaryGreen,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: isLoading
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(color: Colors.white),
                      )
                    : const Text(
                        'Join Farm',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
