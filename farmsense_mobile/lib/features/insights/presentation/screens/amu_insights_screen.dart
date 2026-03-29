
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../theme/app_theme.dart';
import '../../../../shared/widgets/glass_card.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/providers/repository_providers.dart';
import '../../../../models/livestock_model.dart';
import '../../../../models/drug_model.dart';
import '../../../../models/insight_model.dart';

import 'package:go_router/go_router.dart';
import '../../../../routes/app_router.dart';

class AMUInsightsScreen extends ConsumerStatefulWidget {
  const AMUInsightsScreen({super.key});

  @override
  ConsumerState<AMUInsightsScreen> createState() => _AMUInsightsScreenState();
}

class _AMUInsightsScreenState extends ConsumerState<AMUInsightsScreen> {
  String? _selectedLivestockId;
  bool _isLoading = false;
  bool _isGenerating = false;
  Map<String, dynamic>? _chartData;
  String _aiInsights = '';
  List<Livestock> _livestockList = [];

  @override
  void initState() {
    super.initState();
    _fetchLivestock();
  }

  Future<void> _fetchLivestock() async {
    setState(() => _isLoading = true);
    try {
      final livestock = await ref.read(livestockRepositoryProvider).getAllLivestock(pageSize: 100);
      
      // Sort by Tag ID
      livestock.sort((a, b) => a.tagId.compareTo(b.tagId));
      
      if (mounted) {
        setState(() {
          _isLoading = false;
          _livestockList = livestock;
          // Pre-select the first animal if available
          if (livestock.isNotEmpty) {
             _selectedLivestockId = livestock.first.id.toString();
          }
        });
      }
    } catch (e) {
      debugPrint('Error fetching livestock: $e');
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(content: Text('Failed to load livestock: $e')),
        );
      }
    }
  }

  Future<void> _loadInsights() async {
    if (_selectedLivestockId == null) return;

    setState(() {
      _isGenerating = true;
      _chartData = null; // Clear previous
      _aiInsights = '';
    });

    try {
      final livestockId = int.parse(_selectedLivestockId!);
      
      debugPrint('DEBUG: Fetching AMU Chart Data for livestockId: $livestockId');
      
      // 1. Fetch Backend Aggregated Data (Synced with Desktop App)
      final backendData = await ref.read(drugRepositoryProvider).getAMUChartData(livestockId);
      
      // 2. Fetch Insights (Optional - Handle ANY error safely)
      List<AiInsight> insightsList = [];
      try {
        insightsList = await ref.read(insightRepositoryProvider).getLivestockInsights(livestockId: livestockId);
      } catch (e) {
        debugPrint('Insights API fetch failed (non-fatal): $e');
      }

      // --- Process AI Insights Text ---
      final buffer = StringBuffer();
      final summary = (backendData['summary'] as Map<String, dynamic>?) ?? {
        'total_treatments': 0,
        'unique_drugs': 0,
        'time_period': 'N/A',
      };
      
      if (insightsList.isNotEmpty) {
           buffer.writeln("Found ${insightsList.length} relevant insights:\n");
           for (var insight in insightsList) {
              buffer.writeln("• ${insight.title} (${insight.severity.toUpperCase()})");
              buffer.writeln("  ${insight.description}\n");
           }
      } else {
        // Fallback text if no specific AI insights returned
         final totalTreatments = summary['total_treatments'] as int? ?? 0;
         if (totalTreatments > 5) {
           buffer.writeln("High antimicrobial usage detected based on records. Consider reviewing treatment protocols.");
         } else {
           buffer.writeln("Antimicrobial usage is within normal limits. Good job maintaining herd health.");
         }
      }

      if (mounted) {
        setState(() {
          _isGenerating = false;
          _aiInsights = buffer.toString();
          
          // Map backend response specifically to UI expected format
          // Backend returns: { "chart_data": { "labels": [...], "datasets": [...] }, "summary": {...} }
          // UI expects: { "summary": ..., "usage_history": [...] }
          
          // Transform backend data for multi-bar chart
          // Backend returns: 
          // labels: ['Jan 2024', 'Feb 2024', ...]
          // datasets: [ { label: 'Tylosin', data: [0, 2, ...] }, { label: 'Amoxicillin', data: [1, 0, ...] } ]
          
          final backendChart = backendData['chart_data'] as Map<String, dynamic>? ?? {};
          final datasets = (backendChart['datasets'] as List?) ?? [];
          final labels = (backendChart['labels'] as List?)?.map((e) => e.toString()).toList() ?? [];
          
          _chartData = {
            'summary': summary,
            'chart_labels': labels,
            'chart_datasets': datasets, 
          };
        });
      }

    } catch (e) {
      debugPrint('Error loading insights: $e');
      if (mounted) {
         setState(() {
            _isGenerating = false;
            
            // Handle the specific 404 / 403 authorization error for labourers
            final errorString = e.toString().toLowerCase();
            if (errorString.contains("404") || errorString.contains("livestock not found") || errorString.contains("don't own it")) {
              _aiInsights = "🔒 Access Restricted\n\nOnly Farm Owners and Managers have authorization to view Analytics and AI Insights for livestock. Your account does not have the required permissions.";
            } else {
              _aiInsights = "⚠️ Error analyzing data.\n\n$e";
            }
            
            // Provide empty chart data so the screen doesn't crash on null
            _chartData = {
              'summary': {
                'total_treatments': 0,
                'unique_drugs': 0,
                'time_period': 'N/A',
              },
              'chart_labels': [],
              'chart_datasets': [], 
            };
         });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true, // Allow body to go behind app bar for gradient background
      appBar: AppBar(
        title: const Text('AMU Insights', style: TextStyle(fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(RoutePaths.dashboard),
        ),
        backgroundColor: Colors.transparent, // Transparent for glass effect
        foregroundColor: Colors.white,
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [FarmColors.primaryGreen, FarmColors.accentGreen],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () async {
              await _fetchLivestock();
              if (_selectedLivestockId != null) {
                _loadInsights();
              }
            },
            tooltip: 'Refresh Data',
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
             begin: Alignment.topCenter,
             end: Alignment.bottomCenter,
             colors: [
               Color(0xFFF5F7FA), // Light grey-blue
               Color(0xFFE4E9F2), // Slightly darker
             ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Controls Section
                  GlassCard(
                  opacity: 0.8,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: _isLoading 
                        ? const Center(child: Padding(padding: EdgeInsets.all(20.0), child: CircularProgressIndicator()))
                        : _livestockList.isEmpty 
                        ? Center(
                            child: Column(
                              children: [
                                const Text('No livestock found.', style: TextStyle(color: Colors.grey)),
                                const SizedBox(height: 8),
                                ElevatedButton.icon(
                                  onPressed: () => context.push(RoutePaths.addLivestock),
                                  icon: const Icon(Icons.add),
                                  label: const Text('Add Livestock'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: FarmColors.primaryGreen,
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                         Row(
                           children: [
                             const Icon(Icons.pets, size: 20, color: FarmColors.primaryGreen),
                             const SizedBox(width: 8),
                             Text('Select Livestock', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: FarmColors.primaryGreen)),
                           ],
                         ),
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.grey[100],
                                  border: Border.all(color: Colors.grey[300]!),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<String>(
                                      value: _selectedLivestockId,
                                      hint: const Text('Choose animal...', overflow: TextOverflow.ellipsis),
                                    isExpanded: true,
                                    icon: const Icon(Icons.arrow_drop_down_circle, color: FarmColors.primaryGreen),
                                    style: const TextStyle(fontSize: 16, color: Colors.black87, fontWeight: FontWeight.w500),

                                      items: _livestockList.map((animal) {
                                        return DropdownMenuItem<String>(
                                          value: animal.id.toString(),
                                          child: Text(animal.tagId),
                                        );
                                      }).toList(),
                              onChanged: (val) {
                                      setState(() {
                                        _selectedLivestockId = val;
                                      });
                                    },
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            ElevatedButton(
                              onPressed: (_selectedLivestockId != null && !_isGenerating) ? _loadInsights : null,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: FarmColors.primaryGreen,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                elevation: 2,
                                disabledBackgroundColor: Colors.grey[300],
                              ),
                              child: _isGenerating 
                                ? const SizedBox(
                                    width: 20, 
                                    height: 20, 
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)
                                  )
                                : const Text('Generate', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
    
                const SizedBox(height: 24),
    
                if (_chartData != null) ...[
                  // Chart & Stats Layout
                  _buildSummarySection(),
    
                  const SizedBox(height: 24),
    
                  _buildChartCard(),
    
                  const SizedBox(height: 24),
    
                  // AI Insights Card
                  if (_aiInsights.isNotEmpty)
                    _buildAiInsightsCard(),
                ] else if (!_isGenerating && _selectedLivestockId != null) ...[
                    // Empty state prompt
                    const SizedBox(height: 40),
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.analytics_outlined, size: 64, color: Colors.grey[300]),
                          const SizedBox(height: 16),
                          Text("Tap 'Generate Insights' to analyze data", style: TextStyle(color: Colors.grey[500])),
                        ],
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSummarySection() {
     final summary = _chartData!['summary'];
     return Column(
       crossAxisAlignment: CrossAxisAlignment.start,
       children: [
         Padding(
           padding: const EdgeInsets.symmetric(horizontal: 4.0),
           child: Text('Performance Summary', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: FarmColors.dark)),
         ),
         const SizedBox(height: 12),
         LayoutBuilder(builder: (context, constraints) {
           // Use grid layout for better alignment
           // We have 3 cards now (removed Drug Types), so let's make them fit nicely.
           // On mobile, maybe 2 top, 1 bottom full width? Or just Wrap.
           
           final double halfWidth = (constraints.maxWidth - 16) / 2;
           
           return Wrap(
             spacing: 16,
             runSpacing: 16,
             children: [
                _buildStatCard(
                  'Total Treatments', 
                  '${summary['total_treatments']}', 
                  Icons.medical_services_outlined,
                  const Color(0xFFFF8042), // Orange
                  const Color(0xFFFFF0E6),  // Light Orange
                   width: halfWidth,
                ),
                _buildStatCard(
                  'Unique Drugs', 
                  '${summary['unique_drugs']}', 
                   Icons.science_outlined,
                  const Color(0xFF8884d8), // Purple
                  const Color(0xFFF3F2FC),  // Light Purple
                   width: halfWidth,
                ),
                _buildStatCard(
                  'Time Period', 
                  '${summary['time_period']}', 
                   Icons.date_range_outlined,
                  const Color(0xFF00C49F), // Teal
                  const Color(0xFFE6F9F5), // Light Teal
                   width: constraints.maxWidth, // Full width
                   isWide: true,
                ),
             ],
           );
         }),
       ],
     );
  }


  Widget _buildStatCard(String label, String value, IconData icon, Color textColor, Color bgColor, {double? width, bool isWide = false}) {
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4)),
          BoxShadow(color: textColor.withOpacity(0.1), blurRadius: 0, offset: const Offset(0, 0), spreadRadius: 1), // Subtle border effect
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: isWide ? MainAxisAlignment.start : MainAxisAlignment.center,
        children: [
           Container(
             padding: const EdgeInsets.all(10),
             decoration: BoxDecoration(
               color: bgColor,
               shape: BoxShape.circle,
             ),
             child: Icon(icon, color: textColor, size: 24),
           ),
           SizedBox(width: isWide ? 16 : 0),
           if (isWide) ...[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor)),
                    Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                  ],
                ),
              )
           ] else ...[
             const SizedBox(width: 4), // Small spacer only for column layout perception in row
           ],
           if (!isWide) ... [
             const SizedBox(width: 8),
             Flexible( // Ensure text wraps and doesn't overflow
               child: Column(
                 crossAxisAlignment: CrossAxisAlignment.start,
                 children: [
                   Text(
                     value,
                     style: TextStyle(
                       fontSize: 20,
                       fontWeight: FontWeight.bold,
                       color: textColor,
                     ),
                   ),
                   Text(
                     label,
                     style: TextStyle(
                       fontSize: 11,
                       color: Colors.grey[600],
                       height: 1.1,
                     ),
                     maxLines: 2,
                     overflow: TextOverflow.ellipsis,
                   ),
                 ],
               ),
             ),
           ]
        ],
      ),
    );
  }

  Widget _buildChartCard() {
    final labels = (_chartData!['chart_labels'] as List?)?.map((e) => e.toString()).toList() ?? [];
    final datasets = _chartData!['chart_datasets'] as List<dynamic>? ?? [];
    
    // Desktop Colors: '#0088FE', '#00C49F', '#FFBB28', '#FF8042', '#8884D8', '#82CA9D'
    final List<Color> drugColors = [
      const Color(0xFF0088FE),
      const Color(0xFF00C49F),
      const Color(0xFFFFBB28),
      const Color(0xFFFF8042),
      const Color(0xFF8884D8),
      const Color(0xFF82CA9D),
    ];

    // Calculate maxY
    double maxY = 5.0;
    if (datasets.isNotEmpty) {
      double maxCount = 0;
      for (var dataset in datasets) {
         final data = (dataset['data'] as List?) ?? [];
         for (var val in data) {
            if ((val as num).toDouble() > maxCount) maxCount = (val as num).toDouble();
         }
      }
      if (maxCount > 5) maxY = maxCount + 2;
    }

    return GlassCard(
      opacity: 0.9,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Drug Usage History',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF0E6),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text('Last 12 Months', style: TextStyle(fontSize: 10, color: Color(0xFFFF8042), fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 32),
            AspectRatio(
              aspectRatio: 1.5, 
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: maxY,
                  barTouchData: BarTouchData(
                    enabled: true,
                    touchTooltipData: BarTouchTooltipData(
                      tooltipBgColor: Colors.blueGrey.withOpacity(0.9),
                      tooltipRoundedRadius: 8,
                      tooltipPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      tooltipMargin: 8,
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        final date = labels[group.x.toInt()];
                        final dataset = datasets[rodIndex];
                        final drugName = dataset['label'];
                        final value = rod.toY;
                        
                        return BarTooltipItem(
                          '$date\n',
                          const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                          children: <TextSpan>[
                             TextSpan(
                               text: '$drugName: ${value.toInt()}',
                               style: TextStyle(color: drugColors[rodIndex % drugColors.length], fontSize: 11),
                             ),
                          ],
                        );
                      },
                    ),
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        interval: 1, 
                        getTitlesWidget: (double value, TitleMeta meta) {
                          if (value.toInt() >= 0 && value.toInt() < labels.length) {
                             final dateStr = labels[value.toInt()];
                             final parts = dateStr.split(' ');
                             final label = parts.length > 1 ? '${parts[0]}\n${parts[1].substring(2)}' : dateStr;
                             
                             return Padding(
                               padding: const EdgeInsets.only(top: 8.0),
                               child: Transform.rotate(
                                 angle: -0.8, // Rotate ~45 degrees
                                 child: Text(
                                   label, 
                                   style: TextStyle(fontSize: 9, color: Colors.grey[600], fontWeight: FontWeight.w500),
                                   textAlign: TextAlign.center,
                                 ),
                               ),
                             );
                          }
                          return const Text('');
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        getTitlesWidget: (value, meta) {
                           if (value % 1 == 0 && value < meta.max) {
                             return Text(value.toInt().toString(), style: TextStyle(fontSize: 10, color: Colors.grey[600]));
                           }
                           return const Text('');
                        },
                      ),
                    ),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  gridData: FlGridData(
                    show: true, 
                    drawVerticalLine: false,
                    horizontalInterval: 1,
                    getDrawingHorizontalLine: (value) => FlLine(
                      color: Colors.grey[300]!, 
                      strokeWidth: 1,
                      dashArray: [4, 4],
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: List.generate(labels.length, (index) {
                     // Create a bar rod for each dataset (drug) at this time index
                     List<BarChartRodData> rods = [];
                     
                     for (int i = 0; i < datasets.length; i++) {
                        final data = (datasets[i]['data'] as List?) ?? [];
                        final val = (index < data.length) ? (data[index] as num).toDouble() : 0.0;
                        
                        // Only show rod if value > 0 OR if it's the first one (as base) -- actually, 
                        // for multi-bar, we usually show them side-by-side or stacked. 
                        // FL Chart Grouped: shows side-by-side by default.
                        
                        rods.add(
                          BarChartRodData(
                            toY: val, 
                            color: drugColors[i % drugColors.length],
                            width: 6, // Narrower for better drug separation in group
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
                          )
                        );
                     }
                     
                     // If no data, add a "ghost" rod to keep spacing? 
                     // No, axis handles spacing. But we need a background if ALL are 0?
                     // Let's add a background rod if strictly empty?
                     // For now, simpler: Just render the rods.
                     
                     return BarChartGroupData(
                       x: index,
                       barRods: rods,
                       barsSpace: 2, // Tighter space between drug bars
                     );
                  }),
                ),
              ),
            ),
            // Legend
            const SizedBox(height: 16),
             Wrap(
               spacing: 12,
               runSpacing: 10,
               children: List.generate(datasets.length, (index) {
                 return Container(
                   padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                   decoration: BoxDecoration(
                     color: drugColors[index % drugColors.length].withOpacity(0.1),
                     borderRadius: BorderRadius.circular(20),
                     border: Border.all(color: drugColors[index % drugColors.length].withOpacity(0.3)),
                   ),
                   child: Row(
                     mainAxisSize: MainAxisSize.min,
                     children: [
                       Container(
                         width: 8, 
                         height: 8, 
                         decoration: BoxDecoration(
                           color: drugColors[index % drugColors.length],
                           shape: BoxShape.circle,
                         ),
                       ),
                       const SizedBox(width: 6),
                       Text(
                         datasets[index]['label'], 
                         style: TextStyle(
                           fontSize: 11, 
                           color: drugColors[index % drugColors.length].darker(),
                           fontWeight: FontWeight.w600,
                         ),
                       ),
                     ],
                   ),
                 );
               }),
             )
          ],
        ),
      ),
    );
  }

  Widget _buildAiInsightsCard() {
    return GlassCard(
      opacity: 0.95,
      border: Border.all(color: FarmColors.primaryGreen.withOpacity(0.3), width: 1.5),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: FarmColors.primaryGreen.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.auto_awesome, color: FarmColors.primaryGreen, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded( // Wrap text
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AI Analysis',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                      const Text(
                        'Based on treatment history',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),
            // Parse and style the insight text customly
            Text(
              _aiInsights,
              style: const TextStyle(
                fontSize: 15, 
                height: 1.6, 
                color: Color(0xFF333333),
                fontFamily: 'Roboto', // Ensure readable font
              ),
              textAlign: TextAlign.left,
            ),
          ],
        ),
      ),
    );
  }
}
