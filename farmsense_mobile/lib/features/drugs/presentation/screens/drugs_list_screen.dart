
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../theme/app_theme.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/providers/repository_providers.dart';
import '../../../../routes/app_router.dart';
import '../../../../models/drug_catalog_model.dart';

class DrugsListScreen extends ConsumerStatefulWidget {
  const DrugsListScreen({super.key});

  @override
  ConsumerState<DrugsListScreen> createState() => _DrugsListScreenState();
}

class _DrugsListScreenState extends ConsumerState<DrugsListScreen> {
  List<DrugCatalogItem> _drugs = [];
  List<DrugCatalogItem> _filteredDrugs = [];
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadDrugs();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadDrugs() async {
    setState(() => _isLoading = true);
    try {
      final drugs = await ref.read(drugRepositoryProvider).getDrugCatalog();
      if (mounted) {
        setState(() {
          _drugs = drugs;
          _filteredDrugs = drugs;
          _isLoading = false;
        });
        _onSearchChanged(); 
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error loading drugs: $e')));
      }
    }
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredDrugs = _drugs.where((d) => d.name.toLowerCase().contains(query)).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Drugs',
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(RoutePaths.dashboard),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
           await context.push(RoutePaths.addDrug);
           _loadDrugs();
        },
        backgroundColor: FarmColors.primaryGreen,
        child: const Icon(Icons.add),
      ),
      body: Container(
         decoration: const BoxDecoration(
          gradient: LinearGradient(
             begin: Alignment.topCenter,
             end: Alignment.bottomCenter,
             colors: [Color(0xFFF5F7FA), Color(0xFFE4E9F2)],
          ),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search by name',
                  prefixIcon: const Icon(Icons.search, color: Colors.grey),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                ),
              ),
            ),
            Expanded(
              child: _isLoading 
                ? const Center(child: CircularProgressIndicator())
                : _filteredDrugs.isEmpty
                    ? Center(child: Text('No drugs found', style: TextStyle(color: Colors.grey[600])))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        itemCount: _filteredDrugs.length,
                        itemBuilder: (context, index) {
                          final drug = _filteredDrugs[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12.0),
                            child: GlassCard(
                              opacity: 0.9,
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(drug.name, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${drug.activeIngredient ?? '-'} • ${drug.unit ?? '-'}', 
                                      style: TextStyle(color: Colors.grey[700]),
                                    ),
                                    if (drug.notes != null && drug.notes!.isNotEmpty) ...[
                                      const SizedBox(height: 8),
                                      Text(drug.notes!, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                                    ]
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
            ),
          ],
        ),
      ),
    );
  }
}
