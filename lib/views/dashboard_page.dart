import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/step_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/progress_ring.dart';
import '../widgets/metric_card.dart';
import '../widgets/glass_card.dart';
import '../widgets/path_painter.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:screenshot/screenshot.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final ScreenshotController screenshotController = ScreenshotController();

  String _getMotivationalMessage(int steps, int goal) {
    double progress = steps / goal;
    if (progress >= 1.0) return "Goal Smashed! 🔥";
    if (progress >= 0.8) return "Almost there! Keep going! 🚀";
    if (progress >= 0.5) return "Halfway through! You got this! 💪";
    if (steps > 0) return "Every step counts! 👣";
    return "Time to get moving! 👟";
  }

  @override
  Widget build(BuildContext context) {
    final stepProvider = Provider.of<StepProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final accentColor = themeProvider.accentColor;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Summary', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24)),
        centerTitle: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () => _shareSummary(context),
          ),
        ],
      ),
      body: Screenshot(
        controller: screenshotController,
        child: Container(
          color: Theme.of(context).scaffoldBackgroundColor,
          child: AnimationLimiter(
            child: SingleChildScrollView(
              child: Column(
                children: AnimationConfiguration.toStaggeredList(
                  duration: const Duration(milliseconds: 600),
                  childAnimationBuilder: (widget) => SlideAnimation(
                    verticalOffset: 50.0,
                    child: FadeInAnimation(child: widget),
                  ),
                  children: [
                    const SizedBox(height: 20),
            // Progress Ring Section
            Center(
              child: ProgressRing(
                current: stepProvider.todaySteps,
                goal: stepProvider.profile?.dailyStepGoal ?? 10000,
                color: accentColor,
              ),
            ),
            const SizedBox(height: 30),
            
            // Motivational Message
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Text(
                _getMotivationalMessage(
                  stepProvider.todaySteps,
                  stepProvider.profile?.dailyStepGoal ?? 10000,
                ),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: accentColor,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Minto AI Insights
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.auto_awesome, color: accentColor, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'MINTO AI INSIGHTS',
                          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: accentColor,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      stepProvider.predictedGoalTime,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Pace: ${stepProvider.stepsPerMinute.toStringAsFixed(1)} steps/min',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Metrics Grid
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                childAspectRatio: 1.5,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                children: [
                  MetricCard(
                    label: 'Calories',
                    value: stepProvider.calories.toStringAsFixed(0),
                    unit: 'kcal',
                    icon: Icons.local_fire_department,
                    color: Colors.orange,
                  ),
                  MetricCard(
                    label: 'Distance',
                    value: stepProvider.distance.toStringAsFixed(2),
                    unit: stepProvider.profile?.isMetric ?? true ? 'km' : 'mi',
                    icon: Icons.directions_walk,
                    color: Colors.blue,
                  ),
                  MetricCard(
                    label: 'Active Time',
                    value: stepProvider.activeMinutes.toString(),
                    unit: 'min',
                    icon: Icons.timer,
                    color: Colors.purple,
                  ),
                  MetricCard(
                    label: 'Goal Progress',
                    value: ((stepProvider.todaySteps / (stepProvider.profile?.dailyStepGoal ?? 10000)) * 100).toStringAsFixed(0),
                    unit: '%',
                    icon: Icons.trending_up,
                    color: accentColor,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 7-Day Trend Chart Preview
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: GlassCard(
                height: 200,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '7-Day Trend',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 20),
                    Expanded(
                      child: LineChart(
                        LineChartData(
                          gridData: const FlGridData(show: false),
                          titlesData: const FlTitlesData(show: false),
                          borderData: FlBorderData(show: false),
                          lineBarsData: [
                            LineChartBarData(
                              spots: _generateSpots(stepProvider.history),
                              isCurved: true,
                              color: accentColor,
                              barWidth: 4,
                              isStrokeCapRound: true,
                              dotData: const FlDotData(show: false),
                              belowBarData: BarAreaData(
                                show: true,
                                color: accentColor.withValues(alpha: 0.1),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // GPS Workout Card
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: GlassCard(
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              stepProvider.isWorkoutActive ? 'ACTIVE WORKOUT' : 'READY TO GO?',
                              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                color: stepProvider.isWorkoutActive ? Colors.red : accentColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              stepProvider.isWorkoutActive 
                                ? '${stepProvider.workoutDistance.toStringAsFixed(2)} km · ${stepProvider.workoutDuration}'
                                : 'Start a GPS tracked walk',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        ElevatedButton(
                          onPressed: () {
                            if (stepProvider.isWorkoutActive) {
                              stepProvider.stopWorkout();
                            } else {
                              stepProvider.startWorkout();
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: stepProvider.isWorkoutActive ? Colors.red : accentColor,
                            foregroundColor: Colors.white,
                            shape: const CircleBorder(),
                            padding: const EdgeInsets.all(16),
                          ),
                          child: Icon(stepProvider.isWorkoutActive ? Icons.stop : Icons.play_arrow),
                        ),
                      ],
                    ),
                    if (stepProvider.isWorkoutActive && stepProvider.workoutPath.length >= 2)
                      Padding(
                        padding: const EdgeInsets.only(top: 16.0),
                        child: Container(
                          height: 150,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: CustomPaint(
                            painter: PathPainter(
                              path: stepProvider.workoutPath,
                              color: accentColor,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Achievement Preview (Glass Card)
            GlassCard(
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.stars, color: accentColor),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Current Streak',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
                      ),
                      Text(
                        '5 Days', // Static for now, can be computed from history
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const Spacer(),
                  const Icon(Icons.chevron_right, color: Colors.grey),
                ],
              ),
            ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _shareSummary(BuildContext context) async {
    final image = await screenshotController.capture();
    if (image == null) return;

    if (!context.mounted) return;

    final directory = await getTemporaryDirectory();
    final imagePath = await File('${directory.path}/minto_summary.png').create();
    await imagePath.writeAsBytes(image);

    if (!context.mounted) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Share Summary'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.memory(image),
            const SizedBox(height: 16),
            const Text('Image saved to temporary storage! (In a real app, this would open the share tray)'),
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
  }

  List<FlSpot> _generateSpots(List<dynamic> history) {
    if (history.isEmpty) return [const FlSpot(0, 0)];
    final last7 = history.length > 7 ? history.sublist(history.length - 7) : history;
    return List.generate(last7.length, (index) {
      return FlSpot(index.toDouble(), last7[index].steps.toDouble());
    });
  }
}
