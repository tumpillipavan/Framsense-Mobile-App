import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../theme/app_theme.dart';
import '../../../../core/services/repositories.dart';
import '../../../../shared/providers/repository_providers.dart';
import '../../../../models/yield_model.dart';
import '../../../../routes/app_router.dart';
import '../widgets/yield_record_form.dart';

/// Milk Yield Tracking Screen
class YieldScreen extends ConsumerStatefulWidget {
  const YieldScreen({super.key});

  @override
  ConsumerState<YieldScreen> createState() => _YieldScreenState();
}

class _YieldScreenState extends ConsumerState<YieldScreen> {
  bool _isLoading = true;
  List<YieldRecord> _records = [];
  YieldStatistics? _stats;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    try {
      final repo = ref.read(yieldRepositoryProvider);
      final records = await repo.getYieldRecords();
      
      if (mounted) {
        setState(() {
          _records = records;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error fetching yield data: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showAddYieldDialog() {
    showDialog(
      context: context,
      builder: (context) => YieldRecordForm(
        onSaved: _fetchData,
      ),
    );
  }

  Map<String, String> _calculateStats() {
    if (_records.isEmpty) return {'avg': '0', 'today': '0'};
    
    double total = 0;
    double todayTotal = 0;
    final now = DateTime.now();
    
    for (var r in _records) {
      // Only sum quantity for now, regardless of unit (simplification)
      total += r.quantity;
      if (r.date.year == now.year && r.date.month == now.month && r.date.day == now.day) {
        todayTotal += r.quantity;
      }
    }
    
    final avg = total / _records.length;
    return {
      'avg': avg.toStringAsFixed(1),
      'today': todayTotal.toStringAsFixed(1),
    };
  }

  List<FlSpot> _getChartSpots() {
    if (_records.isEmpty) return [];
    final sorted = List<YieldRecord>.from(_records)..sort((a, b) => a.date.compareTo(b.date));
    final recent = sorted.length > 7 ? sorted.sublist(sorted.length - 7) : sorted;
    
    return recent.asMap().entries.map((e) {
      return FlSpot(e.key.toDouble(), e.value.quantity);
    }).toList();
  }
  
  IconData _getIconForType(String type) {
    switch (type.toLowerCase()) {
      case 'milk': return Icons.water_drop;
      case 'eggs': return Icons.egg_alt; // or circle
      case 'meat': return Icons.restaurant;
      case 'wool': return Icons.checkroom;
      case 'manure': return Icons.compost;
      default: return Icons.agriculture;
    }
  }
  
  Color _getColorForType(String type) {
    switch (type.toLowerCase()) {
      case 'milk': return Colors.blue;
      case 'eggs': return Colors.orange;
      case 'meat': return Colors.red;
      case 'wool': return Colors.purple;
      case 'manure': return Colors.brown;
      default: return FarmColors.primaryGreen;
    }
  }

  @override
  Widget build(BuildContext context) {
    final stats = _calculateStats();
    final chartSpots = _getChartSpots();

    return Scaffold(
      backgroundColor: FarmColors.light,
      appBar: AppBar(
        title: const Text('Yield Tracking', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(RoutePaths.dashboard),
        ),
      ),
      body: _isLoading 
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _fetchData,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Production Overview',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const Text('Track production yields and analyze trends', style: TextStyle(color: Colors.grey)),
                    const SizedBox(height: 20),

                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        gradient: const LinearGradient(
                          colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFF59E0B).withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ElevatedButton.icon(
                        onPressed: _showAddYieldDialog,
                        icon: const Icon(Icons.add, color: Colors.white),
                        label: const Text('Record Yield', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), // Back to Orange Record Yield
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFED6C02), // Orange Warning
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            context, 
                            'Avg Quantity', 
                            stats['avg']!, 
                            Icons.analytics,
                            Colors.blue
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildStatCard(
                            context, 
                            'Today Total', 
                            stats['today']!, 
                            Icons.today,
                            FarmColors.primaryGreen
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    if (chartSpots.isNotEmpty) ...[
                      Text(
                        'Yield Trend (Last 7 Records)',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        height: 220,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4)),
                          ],
                        ),
                        child: LineChart(
                          LineChartData(
                            gridData: FlGridData(show: false),
                            titlesData: FlTitlesData(show: false),
                            borderData: FlBorderData(show: false),
                            lineBarsData: [
                              LineChartBarData(
                                spots: chartSpots,
                                isCurved: true,
                                color: FarmColors.primaryGreen,
                                barWidth: 3,
                                isStrokeCapRound: true,
                                dotData: FlDotData(show: true),
                                belowBarData: BarAreaData(
                                  show: true,
                                  color: FarmColors.primaryGreen.withOpacity(0.1),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],

                    Text(
                      'Recent Records',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    
                    if (_records.isEmpty) 
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24), // Increased padding
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
                          ],
                        ),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: const BoxDecoration(
                                color: Color(0xFFFFC107), // Amber/Yellow background for icon
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.analytics, size: 40, color: Colors.white),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              'Production Trends',
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Analyze production data and track performance',
                              style: TextStyle(color: Colors.grey[600], fontSize: 14),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 32),
                            ElevatedButton.icon(
                              onPressed: () { 
                                // Action for Yield Tracking
                                // Could go to insights or open form. Let's open form for now as per "Record Yield". 
                                // Or maybe navigate to Insights? The screenshot button says "+ Yield Tracking".
                                // Given the context "Analyze trends", maybe it goes to charts?
                                // But user said "both forms are same". So it opens the form.
                                _showAddYieldDialog(); 
                              },
                              icon: const Icon(Icons.add, size: 18, color: Colors.white),
                              label: const Text('Yield Tracking', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF10B981), // Emerald Green
                                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                                elevation: 0,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _records.length,
                        itemBuilder: (context, index) {
                          final record = _records[index];
                          final color = _getColorForType(record.yieldType);
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: color.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(_getIconForType(record.yieldType), color: color),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${record.yieldType} - #${record.livestockId}',
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          DateFormat('MMM d, yyyy').format(record.date),
                                          style: TextStyle(color: Colors.grey[600], fontSize: 13),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: color,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      '${record.quantity} ${record.unit}',
                                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildStatCard(BuildContext context, String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 12),
          Text(title, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 20)),
        ],
      ),
    );
  }
}
