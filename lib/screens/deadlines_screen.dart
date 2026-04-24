import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

class DeadlinesScreen extends StatefulWidget {
  const DeadlinesScreen({super.key});

  @override
  State<DeadlinesScreen> createState() => _DeadlinesScreenState();
}

class _DeadlinesScreenState extends State<DeadlinesScreen> {
  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  List<TaxDeadline> _deadlines = [];
  Map<String, bool> _notificationsEnabled = {};

  @override
  void initState() {
    super.initState();
    _initializeNotifications();
    _loadDeadlines();
    _loadNotificationSettings();
  }

  Future<void> _initializeNotifications() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
    );

    await _notifications.initialize(initializationSettings);
  }

  void _loadDeadlines() {
    final now = DateTime.now();
    final currentYear = now.year;
    
    _deadlines = [
      TaxDeadline(
        id: 'annual_return',
        title: 'Annual Income Tax Return',
        description: 'File your annual tax return for the current tax year',
        date: DateTime(currentYear, 9, 30),
        type: DeadlineType.annual,
      ),
      TaxDeadline(
        id: 'q1_advance',
        title: 'Quarterly Advance Tax - Q1',
        description: 'Pay advance tax for July-September quarter',
        date: DateTime(currentYear, 8, 15),
        type: DeadlineType.quarterly,
      ),
      TaxDeadline(
        id: 'q2_advance',
        title: 'Quarterly Advance Tax - Q2',
        description: 'Pay advance tax for October-December quarter',
        date: DateTime(currentYear, 10, 15),
        type: DeadlineType.quarterly,
      ),
      TaxDeadline(
        id: 'q3_advance',
        title: 'Quarterly Advance Tax - Q3',
        description: 'Pay advance tax for January-March quarter',
        date: DateTime(currentYear + 1, 1, 15),
        type: DeadlineType.quarterly,
      ),
      TaxDeadline(
        id: 'q4_advance',
        title: 'Quarterly Advance Tax - Q4',
        description: 'Pay advance tax for April-June quarter',
        date: DateTime(currentYear + 1, 4, 15),
        type: DeadlineType.quarterly,
      ),
    ];
  }

  Future<void> _loadNotificationSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final settings = prefs.getString('notification_settings') ?? '{}';
    final Map<String, dynamic> settingsMap = {};
    
    try {
      final List<String> parts = settings.split(',');
      for (String part in parts) {
        final List<String> keyValue = part.split(':');
        if (keyValue.length == 2) {
          settingsMap[keyValue[0]] = keyValue[1] == 'true';
        }
      }
    } catch (e) {
      // Use default settings
    }

    setState(() {
      for (var deadline in _deadlines) {
        _notificationsEnabled[deadline.id] = settingsMap[deadline.id] ?? true;
      }
    });
  }

  Future<void> _saveNotificationSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final settings = _notificationsEnabled.entries
        .map((e) => '${e.key}:${e.value}')
        .join(',');
    await prefs.setString('notification_settings', settings);
  }

  Future<void> _scheduleNotification(TaxDeadline deadline, int daysBefore) async {
    if (!_notificationsEnabled[deadline.id]!) return;

    final scheduledDate = deadline.date.subtract(Duration(days: daysBefore));
    if (scheduledDate.isBefore(DateTime.now())) return;

    await _notifications.zonedSchedule(
      deadline.hashCode + daysBefore,
      'Tax Reminder: ${deadline.title}',
      'Your tax deadline is in $daysBefore days: ${deadline.description}',
      scheduledDate,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'tax_deadlines',
          'Tax Deadlines',
          channelDescription: 'Notifications for tax deadlines',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> _toggleNotifications(String deadlineId, bool enabled) async {
    setState(() {
      _notificationsEnabled[deadlineId] = enabled;
    });

    await _saveNotificationSettings();

    final deadline = _deadlines.firstWhere((d) => d.id == deadlineId);
    
    // Cancel existing notifications for this deadline
    await _notifications.cancel(deadline.hashCode + 30);
    await _notifications.cancel(deadline.hashCode + 7);
    await _notifications.cancel(deadline.hashCode + 1);

    // Schedule new notifications if enabled
    if (enabled) {
      await _scheduleNotification(deadline, 30);
      await _scheduleNotification(deadline, 7);
      await _scheduleNotification(deadline, 1);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(enabled 
            ? 'Notifications enabled for ${deadline.title}'
            : 'Notifications disabled for ${deadline.title}'),
        backgroundColor: enabled ? Colors.green : Colors.orange,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tax Deadlines & Reminders'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Card(
            color: Colors.blue.withOpacity(0.1),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.notifications_active, color: Colors.blue[700]),
                      const SizedBox(width: 8),
                      Text(
                        'Notification Reminders',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: Colors.blue[700],
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Get notified 30 days, 7 days, and 1 day before each deadline.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ..._deadlines.map((deadline) => _DeadlineCard(
            deadline: deadline,
            notificationsEnabled: _notificationsEnabled[deadline.id] ?? true,
            onToggleNotifications: (enabled) {
              _toggleNotifications(deadline.id, enabled);
            },
          )),
        ],
      ),
    );
  }
}

class _DeadlineCard extends StatelessWidget {
  final TaxDeadline deadline;
  final bool notificationsEnabled;
  final Function(bool) onToggleNotifications;

  const _DeadlineCard({
    required this.deadline,
    required this.notificationsEnabled,
    required this.onToggleNotifications,
  });

  int _daysUntil() {
    final now = DateTime.now();
    final deadlineDate = deadline.date;
    return deadlineDate.difference(now).inDays;
  }

  Color _getDeadlineColor() {
    final days = _daysUntil();
    if (days < 0) return Colors.red;
    if (days <= 7) return Colors.orange;
    if (days <= 30) return Colors.amber;
    return Colors.green;
  }

  String _getDeadlineStatus() {
    final days = _daysUntil();
    if (days < 0) return 'Overdue by ${(-days)} days';
    if (days == 0) return 'Due today!';
    if (days == 1) return 'Due tomorrow';
    return 'Due in $days days';
  }

  @override
  Widget build(BuildContext context) {
    final color = _getDeadlineColor();
    final daysUntil = _daysUntil();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: color.withOpacity(0.1),
                  child: Icon(
                    deadline.type == DeadlineType.annual ? Icons.event : Icons.calendar_today,
                    color: color,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        deadline.title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        deadline.description,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey[600],
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.date_range, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  DateFormat('dd MMM yyyy').format(deadline.date),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _getDeadlineStatus(),
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w500,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.notifications, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  'Notifications',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const Spacer(),
                Switch(
                  value: notificationsEnabled,
                  onChanged: onToggleNotifications,
                  activeColor: Theme.of(context).primaryColor,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class TaxDeadline {
  final String id;
  final String title;
  final String description;
  final DateTime date;
  final DeadlineType type;

  TaxDeadline({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.type,
  });
}

enum DeadlineType { annual, quarterly }
