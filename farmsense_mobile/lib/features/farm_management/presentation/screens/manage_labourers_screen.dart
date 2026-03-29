import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../theme/app_theme.dart';
import '../../domain/farm_management_notifier.dart';

class ManageLabourersScreen extends ConsumerWidget {
  const ManageLabourersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final labourerListState = ref.watch(labourerListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Labourers'),
        backgroundColor: FarmColors.primaryGreen,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'Show Farm Code',
            onPressed: () => _showFarmCode(context, ref),
          ),
        ],
      ),
      body: labourerListState.when(
        data: (labourers) {
          if (labourers.isEmpty) {
            return const Center(
              child: Text('No labourers added yet.'),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: labourers.length,
            itemBuilder: (context, index) {
              final labourer = labourers[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: FarmColors.success,
                    child: Text(
                      labourer.username.isNotEmpty 
                          ? labourer.username[0].toUpperCase() 
                          : 'U',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  title: Text(labourer.fullName),
                  subtitle: Text(labourer.email),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (labourer.status.toLowerCase() == 'pending')
                        IconButton(
                          icon: const Icon(Icons.check_circle_outline, color: FarmColors.success),
                          tooltip: 'Approve',
                          onPressed: () => ref.read(labourerListProvider.notifier).approveLabourer(labourer.id),
                        ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: FarmColors.error),
                        tooltip: 'Remove',
                        onPressed: () => _confirmRemove(context, ref, labourer.id),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showInviteDialog(context, ref),
        label: const Text('Invite Labourer'),
        icon: const Icon(Icons.person_add),
        backgroundColor: FarmColors.primaryGreen,
      ),
    );
  }

  void _showInviteDialog(BuildContext context, WidgetRef ref) {
    final emailController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Invite Labourer'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Enter the email address of the labourer you want to invite.'),
            const SizedBox(height: 16),
            TextField(
              controller: emailController,
              decoration: const InputDecoration(
                labelText: 'Email Address',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (emailController.text.isNotEmpty) {
                Navigator.pop(context);
                try {
                   await ref.read(labourerListProvider.notifier).inviteLabourer(emailController.text);
                   if (context.mounted) {
                     ScaffoldMessenger.of(context).showSnackBar(
                       const SnackBar(content: Text('Invitation sent! (Mock)')),
                     );
                   }
                } catch (e) {
                   if (context.mounted) {
                     ScaffoldMessenger.of(context).showSnackBar(
                       SnackBar(content: Text('Error: $e')),
                     );
                   }
                }
              }
            },
            child: const Text('Invite'),
          ),
        ],
      ),
    );
  }

  void _confirmRemove(BuildContext context, WidgetRef ref, int userId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Labourer'),
        content: const Text('Are you sure you want to remove this labourer from your farm?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await ref.read(labourerListProvider.notifier).removeLabourer(userId);
            },
            child: const Text('Remove', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showFarmCode(BuildContext context, WidgetRef ref) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final farm = await ref.read(labourerListProvider.notifier).getFarmDetails();
      if (context.mounted) {
        Navigator.pop(context); // Close loading
        
        if (farm != null) {
          // Try to find the code field
          final code = farm['code'] ?? farm['share_code'] ?? farm['invite_code'] ?? farm['id'].toString();
          
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Farm Code'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Share this code with your labourers so they can join your farm:'),
                  const SizedBox(height: 16),
                  SelectableText(
                    code,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 2),
                  ),
                  const SizedBox(height: 16),
                  Text('Raw Data (Debug):\n$farm', style: const TextStyle(fontSize: 10, color: Colors.grey)),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ],
            ),
          );
        } else {
           ScaffoldMessenger.of(context).showSnackBar(
             const SnackBar(content: Text('No farm details found.')),
           );
        }
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error fetching farm code: $e')),
        );
      }
    }
  }
}
