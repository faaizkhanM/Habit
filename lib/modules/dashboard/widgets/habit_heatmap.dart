import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../data/providers/habit_provider.dart';

class HabitHeatMap extends StatefulWidget {
  const HabitHeatMap({super.key});

  @override
  State<HabitHeatMap> createState() => _HabitHeatMapState();
}

class _HabitHeatMapState extends State<HabitHeatMap> {
  @override
  Widget build(BuildContext context) {
    return Consumer<HabitProvider>(
      builder: (context, provider, _) {
        return FutureBuilder<Map<DateTime, int>>(
          future: provider.getHeatMapData(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const SizedBox(
                height: 100,
                child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
              );
            }

            final data = snapshot.data!;
            final now = DateTime.now();
            final today = DateTime(now.year, now.month, now.day);
            
            // Calculate start date (12 weeks ago, starting from Sunday)
            // Align to previous Sunday
            final daysSinceSunday = today.weekday % 7;
            final endDate = today;
            final startDate = today.subtract(Duration(days: (11 * 7) + daysSinceSunday));
            
            final totalDays = endDate.difference(startDate).inDays + 1;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Text(
                    "Consistency Map",
                    style: GoogleFonts.spaceMono(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).primaryColor,
                      fontSize: 14,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      // 7 rows (Sun-Sat), ~12 cols
                      // Grid calculation
                      final boxSize = (constraints.maxWidth - (11 * 4)) / 12; // 12 cols, 4px gap

                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: List.generate(12, (colIndex) {
                          return Column(
                            children: List.generate(7, (rowIndex) {
                              final dayOffset = (colIndex * 7) + rowIndex;
                              final date = startDate.add(Duration(days: dayOffset));
                              
                              if (date.isAfter(today)) {
                                return Container(
                                  width: boxSize,
                                  height: boxSize,
                                  margin: EdgeInsets.only(
                                    right: colIndex < 11 ? 4 : 0, 
                                    bottom: rowIndex < 6 ? 4 : 0
                                  ),
                                );
                              }

                              final count = data[date] ?? 0;
                              final color = _getColor(context, count);

                              return Tooltip(
                                message: "${DateFormat('MMM d').format(date)}: $count habits",
                                child: Container(
                                  width: boxSize,
                                  height: boxSize,
                                  margin: EdgeInsets.only(
                                    right: colIndex < 11 ? 4 : 0, 
                                    bottom: rowIndex < 6 ? 4 : 0
                                  ),
                                  decoration: BoxDecoration(
                                    color: color,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                              );
                            }),
                          );
                        }),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Color _getColor(BuildContext context, int count) {
    final primary = Theme.of(context).primaryColor;
    if (count == 0) return Theme.of(context).disabledColor.withValues(alpha: 0.1);
    if (count <= 2) return primary.withValues(alpha: 0.3);
    if (count <= 4) return primary.withValues(alpha: 0.6);
    return primary;
  }
}
