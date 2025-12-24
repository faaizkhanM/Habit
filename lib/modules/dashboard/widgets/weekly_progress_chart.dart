import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:projectapp/data/providers/habit_provider.dart';
import 'package:projectapp/core/constants/app_strings.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:projectapp/data/models/settings.dart';
import 'package:intl/intl.dart';

class WeeklyProgressChart extends StatefulWidget {
  const WeeklyProgressChart({super.key});

  @override
  State<WeeklyProgressChart> createState() => _WeeklyProgressChartState();
}

class _WeeklyProgressChartState extends State<WeeklyProgressChart> {
  List<double> _weeklyStats = [0, 0, 0, 0, 0, 0, 0];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }
  
  Future<void> _loadStats() async {
    final provider = Provider.of<HabitProvider>(context, listen: false);
    final stats = await provider.getWeeklyCompletionStats();
    if (mounted) {
      setState(() {
        _weeklyStats = stats;
        _isLoading = false;
      });
    }
  }

  // Reload when provider updates (via Consumer in parent or manual listen)
  // Actually, simplest is to just fetch on build or using FutureBuilder?
  // Or better, make parent (SummaryScreen) fetch/Consumer it.
  // But let's stick to this widgets logic for now to keep SummaryScreen clean.
  // Ideally, use Consumer here?
  
  @override
  Widget build(BuildContext context) {
    // Re-fetch if dependencies change or just rely on parent rebuilding?
    // Let's wrap in Consumer to ensure it updates when habits change (toggle)
    return Consumer<HabitProvider>(
      builder: (context, provider, child) {
         // Trigger fetch? 
         // getWeeklyCompletionStats is async. calling it in build is bad.
         // But we can call it once. 
         // Let's use FutureBuilder against the provider method? 
         
         return FutureBuilder<List<double>>(
           future: provider.getWeeklyCompletionStats(),
           builder: (context, snapshot) {
             final data = snapshot.data ?? [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0];
             final maxVal = data.fold(0.0, (p, c) => c > p ? c : p) + 2; // slightly higher max
             
             return Container(
                height: 200,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Weekly Activity", // Changed from Failure Rate
                      style: GoogleFonts.spaceMono(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          maxY: maxVal < 5 ? 5 : maxVal,
                          barTouchData: BarTouchData(
                            enabled: true,
                            touchTooltipData: BarTouchTooltipData(
                              getTooltipColor: (group) => Colors.black87,
                              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                                return BarTooltipItem(
                                  '${rod.toY.toInt()} \n🔥',
                                  GoogleFonts.inter(color: Colors.white),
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
                                  if (index < 0 || index >= 7) return const SizedBox.shrink();
                                  
                                  // Last 7 days. Index 6 is Today.
                                  final now = DateTime.now();
                                  final date = now.subtract(Duration(days: 6 - index));
                                  final text = DateFormat.E().format(date)[0]; // M, T, W...
                                  
                                  return SideTitleWidget(
                                    axisSide: meta.axisSide,
                                    space: 4,
                                    child: Text(text, style: const TextStyle(
                                      color: Colors.grey,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    )),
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
                          barGroups: List.generate(7, (index) {
                            return _makeGroupData(index, data[index]);
                          }),
                        ),
                      ),
                    ),
                  ],
                ),
              );
           }
         );
      }
    );
  }

  BarChartGroupData _makeGroupData(int x, double y) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: y > 0 ? const Color(0xFF4ECDC4) : Colors.grey.withValues(alpha: 0.2),
          width: 16,
          borderRadius: BorderRadius.circular(8),
          backDrawRodData: BackgroundBarChartRodData(
            show: true,
            toY: 5, // Ideally dynamic based on max habits? But 5 is good baseline.
            color: Colors.grey.withValues(alpha: 0.1),
          ),
        ),
      ],
    );
  }
}
