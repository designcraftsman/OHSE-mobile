import 'package:oshapp/shared/models/employee.dart';
import 'package:oshapp/shared/models/appointment.dart';
import 'package:oshapp/shared/models/stats.dart';

import 'package:oshapp/shared/models/notification.dart';

class NurseDashboardData {
  final Employee employee;
  final Stats stats;
  final List<Appointment> pendingAppointments;
  final List<Appointment> todayAppointments;
  final int unreadNotifications;
  final List<AppNotification> notifications;

  NurseDashboardData({
    required this.employee,
    required this.stats,
    required this.pendingAppointments,
    required this.todayAppointments,
    required this.unreadNotifications,
    required this.notifications,
  });

  factory NurseDashboardData.fromJson(Map<String, dynamic> json) {
    var notificationList = json['notifications'] as List? ?? [];
    List<AppNotification> notifications = notificationList.map((i) => AppNotification.fromJson(i)).toList();

    return NurseDashboardData(
      employee: Employee.fromJson(json['employee']),
      stats: Stats.fromJson(json['stats']),
      pendingAppointments: (json['pendingAppointments'] as List? ?? [])
          .map((i) => Appointment.fromJson(i))
          .toList(),
      todayAppointments: (json['todayAppointments'] as List? ?? [])
          .map((i) => Appointment.fromJson(i))
          .toList(),
      unreadNotifications: json['unreadNotifications'] ?? 0,
      notifications: notifications,
    );
  }
}
