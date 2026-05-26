import 'package:flutter/material.dart';
import '../services/notification_service.dart';

class NotificationPermissionScreen extends StatelessWidget {
  final VoidCallback onDone;
  const NotificationPermissionScreen({super.key, required this.onDone});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.deepPurple.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Icon(Icons.notifications_active_outlined,
                    color: Colors.deepPurple, size: 42),
              ),
              const SizedBox(height: 28),
              const Text(
                'Enable Notifications',
                style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              const Text(
                'Allow TODO App to send reminders so you never miss a task deadline.',
                style: TextStyle(fontSize: 15, color: Colors.black45, height: 1.5),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 36),
              _buildFeatureItem(
                Icons.schedule_outlined,
                'Scheduled reminders',
                'Get notified at your chosen date & time',
              ),
              _buildFeatureItem(
                Icons.phone_android_outlined,
                'Background delivery',
                'Works even when the app is closed',
              ),
              _buildFeatureItem(
                Icons.shield_outlined,
                'Privacy safe',
                'Only your task data, nothing else',
              ),
              const SizedBox(height: 36),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    await NotificationService().requestPermissions();
                    onDone();
                  },
                  icon: const Icon(Icons.notifications_outlined),
                  label: const Text('Allow Notifications'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    textStyle: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: onDone,
                child: const Text('Not now',
                    style: TextStyle(color: Colors.black38, fontSize: 14)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.deepPurple.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.deepPurple, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: Colors.black87)),
                Text(subtitle,
                    style: const TextStyle(fontSize: 12, color: Colors.black45)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
