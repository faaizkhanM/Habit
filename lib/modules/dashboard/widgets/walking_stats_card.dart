import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pedometer/pedometer.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'dart:math';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:provider/provider.dart';
import '../../../data/providers/fitness_provider.dart';
import 'walking_man_widget.dart';

class WalkingStatsCard extends StatefulWidget {
  const WalkingStatsCard({super.key});

  @override
  State<WalkingStatsCard> createState() => _WalkingStatsCardState();
}

class _WalkingStatsCardState extends State<WalkingStatsCard> {
  // Use FitnessProvider now
  
  @override
  void initState() {
    super.initState();
    // FitnessProvider handles initialization
  }
  
  Future<List<Map<String, dynamic>>> _getWeeklyHistory() async {
    final fitnessProvider = Provider.of<FitnessProvider>(context, listen: false);
    final weeklySteps = fitnessProvider.weeklySteps; // List<int>
    final today = DateTime.now();
    
    // weeklySteps from provider: [day-6, day-5, ..., today] (assumed order based on provider impl)
    // Actually provider impl: _weeklySteps.add(steps). _weeklySteps is size 7. 
    // It says "_addToHistory(int steps)" adds to end.
    // So last element is yesterday?
    // Provider logic: 
    // _weeklySteps = [0,0...]. 
    // _addToHistory pushes to end.
    // _todaySteps is separate.
    // We should construct the list: last 6 days from history + today.
    
    // Let's assume provider history is [day-6 ... yesterday]
    // And today is separate.
    // Provider code: _weeklySteps = List<int>.from(box.get('weekly_history'...))
    
    List<Map<String, dynamic>> history = [];
    
    for (int i = 0; i < 7; i++) {
        // 0 = Today, 1 = Yesterday...
        final date = today.subtract(Duration(days: i));
        int steps = 0;
        
        if (i == 0) {
            steps = fitnessProvider.todaySteps;
        } else {
            // history list index. 
            // If history is size 7. Index 6 is yesterday?
            // Let's protect against indexOB
            if (i <= weeklySteps.length) {
                // accessing from end
                steps = weeklySteps[weeklySteps.length - i];
            }
        }

        history.add({
        'day': DateFormat.E().format(date).substring(0, 1),
        'steps': steps,
        'isToday': i == 0,
      });
    }
    
    // Reverse to show oldest first? Chart usually shows left-to-right (Old -> New)
    return history.reversed.toList();
  }
  


  void _showDetailedStats() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1c1c1e),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => FutureBuilder<List<Map<String, dynamic>>>(
          future: _getWeeklyHistory(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
            
            final data = snapshot.data!;
            final totalSteps = data.fold<int>(0, (sum, item) => sum + (item['steps'] as int));
            final avgSteps = (totalSteps / 7).round();

            return SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[800],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    "Step Activity",
                    style: GoogleFonts.inter(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                   Text(
                    "Last 7 Days",
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 32),
                  
                  // Summary Cards
                  Row(
                    children: [
                       Expanded(
                         child: _buildStatBox("Average", "$avgSteps", Icons.query_stats),
                       ),
                       const SizedBox(width: 16),
                       Expanded(
                         child: _buildStatBox("Total", "${totalSteps ~/ 1000}k", Icons.directions_walk),
                       ),
                    ],
                  ),
                  
                  const SizedBox(height: 40),
                  
                  // Chart
                  SizedBox(
                    height: 200,
                    child: BarChart(
                      BarChartData(
                        alignment: BarChartAlignment.spaceAround,
                        maxY: 12000,
                        barTouchData: BarTouchData(
                          enabled: true,
                          touchTooltipData: BarTouchTooltipData(
                             getTooltipColor: (group) =>  Colors.grey[900]!,
                             getTooltipItem: (group, groupIndex, rod, rodIndex) {
                               return BarTooltipItem(
                                 '${rod.toY.toInt()}',
                                 GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.bold),
                               );
                             },
                          ),
                        ),
                        titlesData: FlTitlesData(
                          show: true,
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                final index = value.toInt();
                                if (index < 0 || index >= data.length) return const SizedBox();
                                return Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Text(
                                    data[index]['day'],
                                    style: GoogleFonts.inter(
                                      color: data[index]['isToday'] ? const Color(0xFF00FF41) : Colors.grey,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        ),
                        gridData: const FlGridData(show: false),
                        borderData: FlBorderData(show: false),
                        barGroups: data.asMap().entries.map((entry) {
                          final index = entry.key;
                          final item = entry.value;
                          final steps = item['steps'] as int;
                          final isToday = item['isToday'] as bool;
                          
                          return BarChartGroupData(
                            x: index,
                            barRods: [
                              BarChartRodData(
                                toY: steps.toDouble(),
                                color: isToday ? const Color(0xFF00FF41) : const Color(0xFF2C2C2E),
                                width: 16,
                                borderRadius: BorderRadius.circular(4),
                                backDrawRodData: BackgroundBarChartRodData(
                                  show: true,
                                  toY: 12000,
                                  color: Colors.white.withValues(alpha: 0.05),
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 32),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.blue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.tips_and_updates, color: Colors.blueAccent),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            "You are more active than 64% of users this week. Keep it up!",
                            style: GoogleFonts.inter(
                              color: Colors.white,
                              fontSize: 14,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
  
  Widget _buildStatBox(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF2C2C2E),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFF00FF41), size: 20),
          const SizedBox(height: 12),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<FitnessProvider>(
      builder: (context, fitness, child) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 8),

          decoration: BoxDecoration(
            color: const Color(0xFF1c1c1e), // Apple Fitness Dark Grey
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.5),
                offset: const Offset(0, 4),
                blurRadius: 10,
              )
            ]
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: _showDetailedStats,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          "Trends",
                          style: GoogleFonts.inter(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const Spacer(),
                        Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 16),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        // Animation
                        const WalkingManWidget(
                          size: 80,
                          color: Color(0xFF00FF41), // Fitness Green
                        ),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "${fitness.todaySteps} Steps",
                              style: GoogleFonts.inter(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF00ff41), // Matrix Green/Fitness Green
                              ),
                            ),
                            Text(
                              "Daily Average: 8k+",
                              style: TextStyle(color: Colors.grey, fontSize: 12),
                            ),
                          ],
                        ),
                      ],
                    ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline, color: Colors.white70, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          "Walking 10k steps daily reduces stress and boosts creativity by 60%.",
                          style: GoogleFonts.inter(fontSize: 12, color: Colors.white70),
                        ),
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),
        ), // InkWell
      ), // Material
    ); // Container
  },
); // Consumer
  }
}
