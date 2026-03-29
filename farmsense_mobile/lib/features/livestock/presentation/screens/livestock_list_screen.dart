import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../models/livestock_model.dart';
import '../../../../theme/app_theme.dart';
import '../../../../shared/providers/repository_providers.dart';

/// Livestock List Screen
class LivestockListScreen extends ConsumerStatefulWidget {
  const LivestockListScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<LivestockListScreen> createState() => _LivestockListScreenState();
}

class _LivestockListScreenState extends ConsumerState<LivestockListScreen> {
  final _searchController = TextEditingController();
  List<Livestock> _livestockList = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchLivestock();
  }

  Future<void> _fetchLivestock() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
      final livestock = await ref.read(livestockRepositoryProvider).getAllLivestock();
      setState(() {
        _livestockList = livestock;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to load livestock: $e';
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Livestock> get _filteredList {
    if (_searchController.text.isEmpty) {
      return _livestockList;
    }
    return _livestockList
        .where(
          (item) =>
              item.tagId.toLowerCase().contains(
                _searchController.text.toLowerCase(),
              ) ||
              item.breed.toLowerCase().contains(
                _searchController.text.toLowerCase(),
              ),
        )
        .toList();
  }

  Future<void> _deleteLivestock(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Livestock?'),
        content: const Text(
          'Are you sure you want to delete this livestock? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      setState(() => _isLoading = true); // Show loading overlay ideally, or just full screen loading
      await ref.read(livestockRepositoryProvider).deleteLivestock(id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Livestock deleted successfully')),
        );
        _fetchLivestock(); // Refresh list
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Livestock Management',
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              context.goNamed('dashboard');
            }
          },
        ),
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by tag or breed...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onChanged: (value) {
                setState(() {});
              },
            ),
          ),

          // Livestock list
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _errorMessage != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(_errorMessage!, textAlign: TextAlign.center),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _fetchLivestock,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      )
                    : _filteredList.isEmpty
                        ? EmptyStateWidget(
                            title: 'No Livestock Found',
                            subtitle: 'Add your first livestock to get started',
                            icon: Icons.pets,
                            actionLabel: 'Add Livestock',
                            onAction: () async {
                              final result = await context.pushNamed('add-livestock');
                              if (result == true) {
                                _fetchLivestock();
                              }
                            },
                          )
                        : RefreshIndicator(
                            onRefresh: _fetchLivestock,
                            child: ListView.builder(
                              itemCount: _filteredList.length,
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                              itemBuilder: (context, index) {
                                final livestock = _filteredList[index];
                                return _LivestockTile(
                                  livestock: livestock,
                                  onEdit: () async { // Make it async to await result
                                    final result = await context.pushNamed(
                                      'edit-livestock',
                                      pathParameters: {'id': livestock.id.toString()},
                                    );
                                    if (result == true) {
                                      _fetchLivestock(); // Refresh if edited
                                    }
                                  },
                                  onDelete: () => _deleteLivestock(livestock.id),
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await context.pushNamed('add-livestock');
          if (result == true) {
            _fetchLivestock();
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _LivestockTile extends StatefulWidget {
  final Livestock livestock;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _LivestockTile({
    required this.livestock,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  State<_LivestockTile> createState() => _LivestockTileState();
}

class _LivestockTileState extends State<_LivestockTile> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final healthColor = _getHealthColor();

    return GestureDetector(
      onTap: () {
        setState(() {
          _isExpanded = !_isExpanded;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Header: Avatar + Tag + Species/Gender (Always Visible)
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: FarmColors.primaryGreen,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                        Icons.pets,
                        color: Colors.white,
                        size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.livestock.tagId,
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        if (_isExpanded)
                          Text(
                            '${widget.livestock.species.capitalize()} • ${widget.livestock.gender.capitalize()}',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: FarmColors.grey,
                                ),
                          ),
                      ],
                    ),
                  ),
                  Icon(
                    _isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: FarmColors.grey,
                  ),
                ],
              ),

              // Expanded Content
              if (_isExpanded) ...[
                const SizedBox(height: 16),
                // Info Box
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4), // Light green background
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInfoRow(context, 'Breed', widget.livestock.breed),
                      const SizedBox(height: 8),
                      _buildInfoRow(
                        context,
                        'Date of Birth',
                        widget.livestock.dateOfBirth
                            .toString()
                            .split(' ')[0],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Footer: Status + Actions
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: healthColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        widget.livestock.healthStatus.displayName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const Spacer(),
                    // Edit Action
                    _ActionButton(
                      icon: Icons.edit,
                      color: const Color(0xFFDCFCE7),
                      iconColor: const Color(0xFF166534),
                      onTap: widget.onEdit,
                    ),
                    const SizedBox(width: 8),
                    // Delete Action
                    _ActionButton(
                      icon: Icons.delete_outline,
                      color: const Color(0xFFFEE2E2),
                      iconColor: const Color(0xFF991B1B),
                      onTap: widget.onDelete,
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label:',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: FarmColors.grey,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: const Color(0xFF374151),
          ),
        ),
      ],
    );
  }

  Color _getHealthColor() {
    switch (widget.livestock.healthStatus) {
      case HealthStatus.healthy:
        return FarmColors.healthy;
      case HealthStatus.sick:
        return FarmColors.sick;
      case HealthStatus.recovering:
        return FarmColors.recovering;
      case HealthStatus.quarantine:
        return FarmColors.quarantine;
    }
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color iconColor;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.color,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        child: Icon(icon, color: iconColor, size: 18),
      ),
    );
  }
}

extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}
