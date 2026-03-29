
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:go_router/go_router.dart';
import '../../../../theme/app_theme.dart';
import '../../../../core/services/repositories.dart';
import '../../../../shared/providers/repository_providers.dart';
import '../../../../routes/app_router.dart';
import '../../../../shared/widgets/glass_card.dart';

class YieldInsightsScreen extends ConsumerStatefulWidget {
  const YieldInsightsScreen({super.key});

  @override
  ConsumerState<YieldInsightsScreen> createState() => _YieldInsightsScreenState();
}

class _YieldInsightsScreenState extends ConsumerState<YieldInsightsScreen> {
  String? _selectedLivestockId;
  bool _isLoading = true;
  bool _isGenerating = false;
  Map<String, dynamic>? _chartData;
  List<dynamic> _livestockList = [];

  @override
  void initState() {
    super.initState();
    _fetchLivestock();
  }

  Future<void> _fetchLivestock() async {
    // _isLoading initialized to true to prevent UI flash
    try {
      final livestock = await ref.read(livestockRepositoryProvider).getAllLivestock();
      if (mounted) {
        setState(() {
          _livestockList = livestock;
          if (livestock.isNotEmpty) {
            _selectedLivestockId = livestock.first.id.toString();
          }
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _loadInsights() async {
    if (_selectedLivestockId == null) return;
    setState(() => _isGenerating = true);
    try {
      final livestockId = int.parse(_selectedLivestockId!);
      // Fetch Yield Insights
      // Note: Backend endpoint /api/yield-insights/chart-data/?livestock_id=...
      final data = await ref.read(yieldRepositoryProvider).getYieldInsights(livestockId);
      
      if (mounted) {
        setState(() {
          _chartData = data;
          _isGenerating = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isGenerating = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true, 
      appBar: AppBar(
        title: const Text('Yield Insights', style: TextStyle(fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(RoutePaths.dashboard),
        ),
        backgroundColor: Colors.transparent, 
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
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
             begin: Alignment.topCenter,
             end: Alignment.bottomCenter,
             colors: [Color(0xFFF5F7FA), Color(0xFFE4E9F2)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildControls(),
                const SizedBox(height: 24),
                if (_chartData != null) ...[
                  _buildSummarySection(),
                  const SizedBox(height: 24),
                  _buildMonthlyYieldChart(),
                  const SizedBox(height: 24),
                  _buildYieldBreakdownPieChart(),
                  const SizedBox(height: 24),
                  _buildYieldByMonthBarChart(),
                ] else if (!_isGenerating && _selectedLivestockId != null) ...[
                   const SizedBox(height: 40),
                   Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.insights, size: 64, color: Colors.grey[300]),
                          const SizedBox(height: 16),
                          Text("Tap 'Generate Insights' to analyze yield data", style: TextStyle(color: Colors.grey[500])),
                        ],
                      ),
                    ),
                ]
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildControls() {
    return GlassCard(
      opacity: 0.8,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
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
                          hint: _livestockList.isEmpty && !_isLoading
                                  ? const Text('No livestock available', style: TextStyle(color: Colors.redAccent))
                                  : const Text('Select Livestock'),
                          isExpanded: true,
                          icon: _isLoading 
                              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                              : const Icon(Icons.arrow_drop_down_circle, color: FarmColors.primaryGreen),
                          style: const TextStyle(fontSize: 16, color: Colors.black87, fontWeight: FontWeight.w500),
                          items: _isLoading 
                            ? [] 
                            : _livestockList.map((animal) {
                                return DropdownMenuItem<String>(
                                  value: animal.id.toString(),
                                  child: Text(animal.tagId),
                                );
                              }).toList(),
                          onChanged: _isLoading ? null : (val) => setState(() => _selectedLivestockId = val),
                        ),
                      ),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: (_selectedLivestockId != null && !_isGenerating && !_isLoading) ? _loadInsights : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: FarmColors.primaryGreen, 
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 2,
                    disabledBackgroundColor: Colors.grey[300],
                  ),
                  child: _isGenerating 
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Generate', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                )
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummarySection() {
     final summary = _chartData!['summary'] ?? {};
     // React code: total_yield, types joined, time_period, months count
     
     return Column(
       crossAxisAlignment: CrossAxisAlignment.start,
       children: [
         Padding(
           padding: const EdgeInsets.symmetric(horizontal: 4.0),
           child: Text('Performance Summary', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: FarmColors.dark)),
         ),
         const SizedBox(height: 12),
         LayoutBuilder(builder: (context, constraints) {
           final double halfWidth = (constraints.maxWidth - 16) / 2;
           
           return Wrap(
             spacing: 16,
             runSpacing: 16,
             children: [
                _buildStatCard(
                  'Total Yield', 
                  '${(summary['total_yield'] as num? ?? 0).toStringAsFixed(1)} L', 
                  Icons.water_drop,
                  const Color(0xFF00C49F), // Teal
                  const Color(0xFFE6F9F5),
                   width: halfWidth,
                ),
                _buildStatCard(
                  'Yield Types', 
                  '${(summary['types'] as List?)?.join(", ") ?? "N/A"}', 
                   Icons.category_outlined,
                  const Color(0xFFFFBB28), // Yellow
                  const Color(0xFFFFF8E1),
                   width: halfWidth,
                ),
                _buildStatCard(
                  'Time Period', 
                  '${summary['time_period'] ?? 'N/A'}', 
                   Icons.date_range_outlined,
                  const Color(0xFF8884d8), // Purple
                  const Color(0xFFF3F2FC), 
                   width: halfWidth,
                ),
                _buildStatCard(
                  'Months Tracked', 
                  '${(_chartData!['labels'] as List?)?.length ?? 0}', 
                   Icons.calendar_view_month_outlined,
                  const Color(0xFFFF8042), // Orange
                  const Color(0xFFFFF0E6), 
                   width: halfWidth,
                ),
             ],
           );
         }),
       ],
     );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color textColor, Color bgColor, {double? width}) {
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4)),
          BoxShadow(color: textColor.withOpacity(0.1), blurRadius: 0, offset: const Offset(0, 0), spreadRadius: 1),
        ],
      ),
      child: Column(
        children: [
           Container(
             padding: const EdgeInsets.all(10),
             decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
             child: Icon(icon, color: textColor, size: 24),
           ),
           const SizedBox(height: 12),
           Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor), textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis),
           const SizedBox(height: 4),
           Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600]), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildMonthlyYieldChart() {
     final labels = (_chartData!['labels'] as List?)?.cast<String>() ?? [];
     final datasets = _chartData!['datasets'] as List?;
     
     // Based on React code: data.datasets[0] is the main trend line for Total Yield
     if (datasets == null || datasets.isEmpty) return const SizedBox.shrink();

     final mainDataset = datasets[0];
     final dataPoints = (mainDataset['data'] as List?)?.map((e) => (e as num).toDouble()).toList() ?? [];

     double maxY = 100.0;
     if (dataPoints.isNotEmpty) {
       double maxVal = dataPoints.reduce((a, b) => a > b ? a : b);
       double calculatedMax = maxVal * 1.2;
       if (calculatedMax > maxY) maxY = calculatedMax;
     }

     return GlassCard(
      opacity: 0.9,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Monthly Yield Trend', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 24),
            AspectRatio(
              aspectRatio: 1.7,
              child: LineChart(
                LineChartData(
                  lineTouchData: LineTouchData(
                    handleBuiltInTouches: true,
                    getTouchedSpotIndicator: (barData, spotIndexes) {
                      return spotIndexes.map((spotIndex) {
                        return TouchedSpotIndicatorData(
                          FlLine(color: FarmColors.primaryGreen, strokeWidth: 2),
                          FlDotData(
                            getDotPainter: (spot, percent, barData, index) {
                              return FlDotCirclePainter(
                                radius: 6,
                                color: Colors.white,
                                strokeWidth: 3,
                                strokeColor: FarmColors.primaryGreen,
                              );
                            },
                          ),
                        );
                      }).toList();
                    },
                    touchTooltipData: LineTouchTooltipData(
                      tooltipBgColor: Colors.blueGrey.withOpacity(0.9),
                      tooltipRoundedRadius: 8,
                      getTooltipItems: (touchedSpots) {
                        return touchedSpots.map((LineBarSpot touchedSpot) {
                          final dateStr = labels[touchedSpot.x.toInt()];
                          return LineTooltipItem(
                            '$dateStr\n',
                            const TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.w500),
                            children: [
                              TextSpan(
                                text: '${touchedSpot.y.toStringAsFixed(1)} L',
                                style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                              ),
                            ],
                          );
                        }).toList();
                      },
                    ),
                  ),
                  gridData: FlGridData(
                     show: true, 
                     drawVerticalLine: false,
                     getDrawingHorizontalLine: (value) => FlLine(color: Colors.grey[300]!, strokeWidth: 1, dashArray: [4, 4]),
                  ),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 32,
                        interval: 1,
                        getTitlesWidget: (value, meta) {
                           if (value.toInt() >= 0 && value.toInt() < labels.length) {
                             final dateStr = labels[value.toInt()];
                             return Padding(
                               padding: const EdgeInsets.only(top: 8.0),
                               child: Text(dateStr.split(' ')[0], style: TextStyle(fontSize: 10, color: Colors.grey[600])),
                             );
                           }
                           return const Text('');
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 40, getTitlesWidget: (value, meta) => Text(value >= 1000 ? '${(value/1000).toStringAsFixed(1)}k' : value.toInt().toString(), style: TextStyle(fontSize: 10, color: Colors.grey[600])))),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  minX: 0,
                  maxX: (labels.length - 1).toDouble(),
                  minY: 0,
                  maxY: maxY,
                  lineBarsData: [
                    LineChartBarData(
                      spots:List.generate(dataPoints.length, (index) => FlSpot(index.toDouble(), dataPoints[index])),
                      isCurved: true,
                      color: const Color(0xFF00C49F), // Teal
                      barWidth: 3,
                      isStrokeCapRound: true,
                      dotData: const FlDotData(show: true),
                      belowBarData: BarAreaData(
                        show: true, 
                        gradient: LinearGradient(
                          colors: [
                            const Color(0xFF00C49F).withOpacity(0.3),
                            const Color(0xFF00C49F).withOpacity(0.0),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildYieldBreakdownPieChart() {
    final datasets = (_chartData!['datasets'] as List?) ?? [];
    if (datasets.isEmpty) return const SizedBox.shrink();

    // Aggregate data for Pie Chart
    List<PieChartSectionData> sections = [];
    
    for (int i = 0; i < datasets.length; i++) {
       final dataset = datasets[i];
       final data = (dataset['data'] as List?)?.map((e) => (e as num).toDouble()).toList() ?? [];
       double total = data.fold(0, (sum, item) => sum + item);
       
       if (total > 0) {
          final colorHex = dataset['backgroundColor'] as String?;
          Color color = Colors.primaries[i % Colors.primaries.length];
          if (colorHex != null && colorHex.startsWith('#')) {
             color = Color(int.parse(colorHex.replaceAll('#', '0xFF')));
          }
          
          sections.add(PieChartSectionData(
            color: color,
            value: total,
            title: '${total.toStringAsFixed(0)}L',
            radius: 50,
            titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
          ));
       }
    }

    if (sections.isEmpty) return const SizedBox.shrink();

    return GlassCard(
      opacity: 0.9,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text('Yield Type Breakdown', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 24),
            AspectRatio(
              aspectRatio: 1.3,
              child: Row(
                children: [
                  Expanded(
                    child: PieChart(
                      PieChartData(
                        sections: sections,
                        centerSpaceRadius: 40,
                        sectionsSpace: 2,
                      ),
                    ),
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: datasets.map((ds) {
                       final colorHex = ds['backgroundColor'] as String?;
                       Color color = Colors.grey;
                       if (colorHex != null && colorHex.startsWith('#')) {
                          color = Color(int.parse(colorHex.replaceAll('#', '0xFF')));
                       }
                       return Padding(
                         padding: const EdgeInsets.symmetric(vertical: 4),
                         child: Row(
                           children: [
                             Container(width: 12, height: 12, color: color),
                             const SizedBox(width: 8),
                             Text(ds['label'] ?? '', style: const TextStyle(fontSize: 12)),
                           ],
                         ),
                       );
                    }).toList(),
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildYieldByMonthBarChart() {
    final labels = (_chartData!['labels'] as List?)?.cast<String>() ?? [];
    final datasets = (_chartData!['datasets'] as List?) ?? [];
    
    if (datasets.isEmpty) return const SizedBox.shrink();

    // Extract Legend Items
    List<Map<String, dynamic>> legendItems = [];
    for(var ds in datasets) {
       final colorHex = ds['backgroundColor'] as String?;
       Color color = Colors.grey;
       if (colorHex != null && colorHex.startsWith('#')) {
          color = Color(int.parse(colorHex.replaceAll('#', '0xFF')));
       }
       legendItems.add({'label': ds['label'], 'color': color});
    }

    // Calculate maxY
    double maxY = 0;
    for (int i=0; i<labels.length; i++) {
       double stackSum = 0;
       for (var ds in datasets) {
          final data = (ds['data'] as List?) ?? [];
          if (i < data.length) stackSum += (data[i] as num).toDouble();
       }
       if (stackSum > maxY) maxY = stackSum;
    }
    maxY = maxY * 1.2;
    if (maxY < 100) maxY = 100;

     return GlassCard(
      opacity: 0.9,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Yield by Month', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 24),
            AspectRatio(
              aspectRatio: 1.5,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: maxY,
                  barTouchData: BarTouchData(
                    enabled: true,
                    touchTooltipData: BarTouchTooltipData(
                      tooltipBgColor: Colors.blueGrey.withOpacity(0.95),
                      tooltipPadding: const EdgeInsets.all(12),
                      tooltipMargin: 8,
                      fitInsideHorizontally: true,
                      fitInsideVertically: true,
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        String label = '';
                        if (group.x.toInt() >= 0 && group.x.toInt() < labels.length) {
                           label = labels[group.x.toInt()];
                        }
                        
                        List<TextSpan> spans = [];
                        for (int i = rod.rodStackItems.length - 1; i >= 0; i--) {
                           final stackItem = rod.rodStackItems[i];
                           final val = stackItem.toY - stackItem.fromY;
                           if (val > 0 && i < datasets.length) {
                              final dsLabel = datasets[i]['label'] ?? 'Unknown';
                              final dsColor = legendItems.length > i ? (legendItems[i]['color'] as Color) : Colors.white;
                              
                              spans.add(TextSpan(
                                text: '\n• $dsLabel: ',
                                style: TextStyle(color: dsColor, fontSize: 11, fontWeight: FontWeight.w500),
                              ));
                              spans.add(TextSpan(
                                text: '${val.toStringAsFixed(1)}L',
                                style: const TextStyle(color: Colors.white, fontSize: 11),
                              ));
                           }
                        }

                        spans.add(TextSpan(
                           text: '\nTotal: ${rod.toY.toStringAsFixed(1)}L',
                           style: const TextStyle(color: Colors.yellowAccent, fontSize: 12, fontWeight: FontWeight.bold, height: 1.5),
                        ));

                        return BarTooltipItem(
                          '$label',
                          const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                          children: spans,
                        );
                      },
                    ),
                  ),
                  gridData: FlGridData(
                     show: true, 
                     drawVerticalLine: false,
                     getDrawingHorizontalLine: (value) => FlLine(color: Colors.grey[300]!, strokeWidth: 1, dashArray: [4, 4]),
                  ),
                  titlesData: FlTitlesData(
                     bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 32,
                        getTitlesWidget: (value, meta) {
                           if (value.toInt() >= 0 && value.toInt() < labels.length) {
                             return Padding(
                               padding: const EdgeInsets.only(top: 8.0),
                               child: Text(labels[value.toInt()].split(' ')[0], style: TextStyle(fontSize: 10, color: Colors.grey[600])),
                             );
                           }
                           return const Text('');
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 40, getTitlesWidget: (value, meta) => Text(value >= 1000 ? '${(value/1000).toStringAsFixed(1)}k' : value.toInt().toString(), style: TextStyle(fontSize: 10, color: Colors.grey[600])))),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: List.generate(labels.length, (index) {
                     List<BarChartRodStackItem> stackItems = [];
                     double currentY = 0;
                     
                     for (var dataset in datasets) {
                        final data = (dataset['data'] as List?) ?? [];
                        final val = (index < data.length) ? (data[index] as num).toDouble() : 0.0;
                        if (val > 0) {
                           final colorHex = dataset['backgroundColor'] as String?;
                           Color color = Colors.grey;
                           if (colorHex != null && colorHex.startsWith('#')) {
                              color = Color(int.parse(colorHex.replaceAll('#', '0xFF')));
                           }
                           
                           stackItems.add(BarChartRodStackItem(currentY, currentY + val, color));
                           currentY += val;
                        }
                     }
                     
                     return BarChartGroupData(
                       x: index,
                       barRods: [
                         BarChartRodData(
                           toY: currentY,
                           width: 16,
                           borderRadius: BorderRadius.zero,
                           rodStackItems: stackItems,
                           color: Colors.transparent, 
                         )
                       ],
                     );
                  }),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
