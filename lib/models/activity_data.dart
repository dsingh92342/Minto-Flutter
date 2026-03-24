import 'package:intl/intl.dart';

class ActivityData {
  final DateTime date;
  final int steps;
  final double calories;
  final double distance;
  final int activeMinutes;

  ActivityData({
    required this.date,
    required this.steps,
    required this.calories,
    required this.distance,
    required this.activeMinutes,
  });

  String get formattedDate => DateFormat('EEE, MMM d').format(date);
  String get dayName => DateFormat('EEE').format(date);

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'steps': steps,
        'calories': calories,
        'distance': distance,
        'activeMinutes': activeMinutes,
      };

  factory ActivityData.fromJson(Map<String, dynamic> json) => ActivityData(
        date: DateTime.parse(json['date']),
        steps: json['steps'],
        calories: json['calories'].toDouble(),
        distance: json['distance'].toDouble(),
        activeMinutes: json['activeMinutes'],
      );
}

class UserProfile {
  final double height; // in cm
  final double weight; // in kg
  final int age;
  final String gender;
  final int dailyStepGoal;
  final bool isMetric;
  final String accentTheme; // Emerald, Ocean, Sunset

  UserProfile({
    required this.height,
    required this.weight,
    required this.age,
    required this.gender,
    required this.dailyStepGoal,
    this.isMetric = true,
    this.accentTheme = 'Emerald',
  });

  Map<String, dynamic> toJson() => {
        'height': height,
        'weight': weight,
        'age': age,
        'gender': gender,
        'dailyStepGoal': dailyStepGoal,
        'isMetric': isMetric,
        'accentTheme': accentTheme,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        height: json['height'].toDouble(),
        weight: json['weight'].toDouble(),
        age: json['age'],
        gender: json['gender'],
        dailyStepGoal: json['dailyStepGoal'],
        isMetric: json['isMetric'] ?? true,
        accentTheme: json['accentTheme'] ?? 'Emerald',
      );
}
