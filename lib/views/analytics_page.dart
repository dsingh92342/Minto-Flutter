import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../providers/step_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/glass_card.dart';

class AnalyticsPage extends StatelessWidget {
  const AnalyticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final stepProvider = Provider.of<StepProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final history = stepProvider.history;
    final accentColor = themeProvider.accentColor;

    // Get last 7 days of data
    final last7Days = history.length > 7 ? history.sublist(history.length - 7) : history;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24)),
        centerTitle: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: AnimationLimiter(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: AnimationConfiguration.toStaggeredList(
              duration: const Duration(milliseconds: 600),
              childAnimationBuilder: (widget) => SlideAnimation(
                verticalOffset: 50.0,
                child: FadeInAnimation(child: widget),
              ),
              children: [
                // Weekly Bar Chart
                GlassCard(
                  height: 300,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Weekly Activity',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 20),
                      Expanded(
                        child: BarChart(
                          BarChartData(
                            alignment: BarChartAlignment.spaceAround,
                            maxY: 15000,
                            barTouchData: BarTouchData(enabled: true),
                            titlesData: FlTitlesData(
                              show: true,
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget: (value, meta) {
                                    if (value.toInt() < last7Days.length) {
                                      return Text(
                                        last7Days[value.toInt()].dayName,
                                        style: const TextStyle(fontSize: 10, color: Colors.grey),
                                      );
                                    }
                                    return const Text('');
                                  },
                                ),
                              ),
                              leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            ),
                            gridData: const FlGridData(show: false),
                            borderData: FlBorderData(show: false),
                            barGroups: List.generate(last7Days.length, (index) {
                              return BarChartGroupData(
                                x: index,
                                barRods: [
                                  BarChartRodData(
                                    toY: last7Days[index].steps.toDouble(),
                                    color: accentColor,
                                    width: 16,
                                    borderRadius: BorderRadius.circular(4),
                                    backDrawRodData: BackgroundBarChartRodData(
                                      show: true,
                                      toY: 15000,
                                      color: accentColor.withValues(alpha: 0.05),
                                    ),
                                  ),
                                ],
                              );
                            }),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                // Insights Section
                _buildInsightCard(
                  context,
                  'Total Steps (7 Days)',
                  _calculateTotalSteps(last7Days).toString(),
                  Icons.directions_run,
                  accentColor,
                ),
                const SizedBox(height: 12),
                _buildInsightCard(
                  context,
                  'Average Steps',
                  _calculateAverageSteps(last7Days).toStringAsFixed(0),
                  Icons.trending_up,
                  Colors.orange,
                ),
                const SizedBox(height: 12),
                _buildInsightCard(
                  context,
                  'Best Day',
                  _findBestDay(last7Days),
                  Icons.emoji_events,
                  Colors.amber,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInsightCard(BuildContext context, String title, String value, IconData icon, Color color) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 16),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
          const Spacer(),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
          ),
        ],
      ),
    );
  }

  int _calculateTotalSteps(List<dynamic> data) {
    return data.fold(0, (sum, item) => sum + (item.steps as int));
  }

  double _calculateAverageSteps(List<dynamic> data) {
    if (data.isEmpty) return 0;
    return _calculateTotalSteps(data) / data.length;
  }

  String _findBestDay(List<dynamic> data) {
    if (data.isEmpty) return 'N/A';
    final best = data.reduce((curr, next) => curr.steps > next.steps ? curr : next);
    return best.dayName;
  }
}
