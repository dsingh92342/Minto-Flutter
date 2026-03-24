import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/step_provider.dart';
import '../providers/theme_provider.dart';
import '../services/notification_service.dart';
import '../models/activity_data.dart';
import '../theme/app_theme.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final stepProvider = Provider.of<StepProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final profile = stepProvider.profile;

    if (profile == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24)),
        centerTitle: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Profile Summary
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: themeProvider.accentColor.withValues(alpha: 0.1),
                  child: Icon(Icons.person, size: 50, color: themeProvider.accentColor),
                ),
                const SizedBox(height: 16),
                Text(
                  'User Name',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
                Text('Active Step Tracker', style: TextStyle(color: Colors.grey)),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // Settings Section: Biometrics
          _buildSectionHeader('Biometrics'),
          _buildSettingTile(
            context,
            'Height',
            '${profile.height.toStringAsFixed(0)} cm',
            Icons.height,
            onTap: () => _showEditDialog(context, 'Height', profile.height.toString()),
          ),
          _buildSettingTile(
            context,
            'Weight',
            '${profile.weight.toStringAsFixed(0)} kg',
            Icons.monitor_weight_outlined,
            onTap: () => _showEditDialog(context, 'Weight', profile.weight.toString()),
          ),
          _buildSettingTile(
            context,
            'Daily Goal',
            '${profile.dailyStepGoal} steps',
            Icons.flag_outlined,
            onTap: () => _showEditDialog(context, 'Goal', profile.dailyStepGoal.toString()),
          ),
          const SizedBox(height: 24),

          // Settings Section: Preferences
          _buildSectionHeader('Preferences'),
          ListTile(
            leading: const Icon(Icons.dark_mode_outlined),
            title: const Text('Dark Mode'),
            trailing: Switch.adaptive(
              value: themeProvider.isDarkMode,
              activeThumbColor: themeProvider.accentColor,
              onChanged: (val) => themeProvider.toggleTheme(),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.straighten),
            title: const Text('Use Metric Units'),
            trailing: Switch.adaptive(
              value: profile.isMetric,
              activeThumbColor: themeProvider.accentColor,
              onChanged: (val) {
                stepProvider.updateProfile(UserProfile(
                  height: profile.height,
                  weight: profile.weight,
                  age: profile.age,
                  gender: profile.gender,
                  dailyStepGoal: profile.dailyStepGoal,
                  isMetric: val,
                  accentTheme: profile.accentTheme,
                ));
              },
            ),
          ),
          ListTile(
            leading: const Icon(Icons.notifications_active_outlined),
            title: const Text('Hourly Reminders'),
            subtitle: const Text('Get nudged to move every hour'),
            trailing: Switch.adaptive(
              value: true, 
              activeThumbColor: themeProvider.accentColor,
              onChanged: (val) {
                if (val) {
                  NotificationService().scheduleHourlyReminder();
                } else {
                  NotificationService().cancelAll();
                }
              },
            ),
          ),
          const SizedBox(height: 24),

          // Settings Section: Theme Colors
          _buildSectionHeader('Theme Colors'),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildColorOption(context, AppTheme.emerald, themeProvider),
              _buildColorOption(context, AppTheme.ocean, themeProvider),
              _buildColorOption(context, AppTheme.sunset, themeProvider),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1.2),
      ),
    );
  }

  Widget _buildSettingTile(BuildContext context, String title, String value, IconData icon, {VoidCallback? onTap}) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value, style: const TextStyle(color: Colors.grey)),
          const Icon(Icons.chevron_right, size: 20, color: Colors.grey),
        ],
      ),
      onTap: onTap,
    );
  }

  Widget _buildColorOption(BuildContext context, Color color, ThemeProvider themeProvider) {
    bool isSelected = themeProvider.accentColor.toARGB32() == color.toARGB32();
    return GestureDetector(
      onTap: () => themeProvider.setAccent(color),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: isSelected ? Border.all(color: color, width: 2) : null,
        ),
        child: CircleAvatar(backgroundColor: color, radius: 15),
      ),
    );
  }

  void _showEditDialog(BuildContext context, String title, String currentValue) {
    final controller = TextEditingController(text: currentValue);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit $title'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(hintText: 'Enter new $title'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              // Logic to update provider (omitted for brevity, but follows same pattern)
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
