import 'package:flutter/material.dart';
import 'package:oshapp/shared/models/notification.dart';
import 'package:oshapp/shared/services/api_service.dart';
import 'package:provider/provider.dart';
import 'package:oshapp/shared/models/appointment.dart';
import 'package:oshapp/features/appointments/appointment_details_screen.dart';
import 'package:oshapp/shared/widgets/appointment_proposal_dialog.dart';

class NotificationScreen extends StatefulWidget {
  final List<AppNotification> initialNotifications;

  const NotificationScreen({super.key, required this.initialNotifications});

  @override
  NotificationScreenState createState() => NotificationScreenState();
}

extension AppNotificationCopy on AppNotification {
  AppNotification copyWith({bool? read}) {
    return AppNotification(
      id: id,
      title: title,
      message: message,
      type: type,
      read: read ?? this.read,
      relatedEntityType: relatedEntityType,
      relatedEntityId: relatedEntityId,
      createdAt: createdAt,
    );
  }
}

class NotificationScreenState extends State<NotificationScreen> {
  late List<AppNotification> _notifications;
  late ApiService _apiService;

  @override
  void initState() {
    super.initState();
    _apiService = Provider.of<ApiService>(context, listen: false);
    // Initialize with the data passed from the parent widget
    _notifications = List.from(widget.initialNotifications);
  }

  Future<void> _refreshNotifications() async {
    try {
      final freshNotifications = await _apiService.getNotifications();
      if (mounted) {
        setState(() {
          _notifications = freshNotifications;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to refresh notifications: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _markAsRead(int notificationId) async {
    try {
      await _apiService.markNotificationAsRead(notificationId);
      if (mounted) {
        setState(() {
          // Update the local state directly for a faster UI response
          final index = _notifications.indexWhere((n) => n.id == notificationId);
          if (index != -1) {
            _notifications[index] = _notifications[index].copyWith(read: true);
          }
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: ${e.toString()}'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _markAllAsRead() async {
    try {
      await _apiService.markAllNotificationsAsRead();
      if (mounted) {
        setState(() {
          // Update all notifications in the local state
          _notifications = _notifications.map((n) => n.copyWith(read: true)).toList();
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Toutes les notifications ont été marquées comme lues.'), backgroundColor: Colors.green),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: ${e.toString()}'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _onNotificationTap(AppNotification notification) async {
    try {
      final entityType = (notification.relatedEntityType ?? '').toUpperCase();
      if (entityType == 'APPOINTMENT' && notification.relatedEntityId != null) {
        await _openAppointmentActions(notification);
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Aucune action disponible pour cette notification.'), backgroundColor: Colors.black87),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
        );
      }
    } finally {
      if (!notification.read) {
        await _markAsRead(notification.id);
      }
    }
  }

  Future<void> _openAppointmentActions(AppNotification notification) async {
    final int appointmentId = notification.relatedEntityId!;
    Appointment appointment;
    try {
      appointment = await _apiService.getAppointmentById(appointmentId);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Impossible de charger le rendez-vous: $e'), backgroundColor: Theme.of(context).colorScheme.error),
        );
      }
      return;
    }

    if (!mounted) return;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: false,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) {
        final theme = Theme.of(ctx);
        final requestedByEmployee = appointment.statusUiCategory == 'REQUESTED';
        final proposedByMedic = appointment.statusUiCategory == 'PROPOSED';

        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Rendez-vous #${appointment.id}', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('Employé: ${appointment.employeeName}', style: theme.textTheme.bodyMedium),
              const SizedBox(height: 4),
              Text('Statut: ${appointment.statusUiDisplay}', style: theme.textTheme.bodyMedium),
              const SizedBox(height: 16),
              Wrap(spacing: 8, runSpacing: 8, children: [
                ElevatedButton.icon(
                  icon: const Icon(Icons.info_outline),
                  label: const Text('Voir détails'),
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => AppointmentDetailsScreen(appointment: appointment)),
                    );
                  },
                ),
                if (proposedByMedic) ...[
                  ElevatedButton.icon(
                    icon: const Icon(Icons.check_circle_outline),
                    label: const Text('Confirmer'),
                    onPressed: () async {
                      Navigator.of(ctx).pop();
                      await _confirmAppointment(appointment.id);
                    },
                  ),
                ] else if (requestedByEmployee) ...[
                  ElevatedButton.icon(
                    icon: const Icon(Icons.event_available_outlined),
                    label: const Text('Proposer un créneau'),
                    onPressed: () async {
                      Navigator.of(ctx).pop();
                      await _proposeAppointmentSlot(appointment);
                    },
                  ),
                ],
              ]),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmAppointment(int appointmentId) async {
    try {
      await _apiService.confirmAppointment(appointmentId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Rendez-vous confirmé avec succès.'), backgroundColor: Colors.green),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de la confirmation: $e'), backgroundColor: Theme.of(context).colorScheme.error),
      );
    }
  }

  Future<void> _proposeAppointmentSlot(Appointment appointment) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (BuildContext context) => AppointmentProposalDialog(appointment: appointment),
    );

    if (result != null && mounted) {
      try {
        await _apiService.proposeAppointmentSlot(
          appointmentId: appointment.id,
          proposedDate: result['proposedDate'],
          comments: result['reason'],
          visitMode: result['visitMode'],
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Proposition envoyée avec succès.'), backgroundColor: Colors.green),
        );
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors de la proposition: $e'), backgroundColor: Theme.of(context).colorScheme.error),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          IconButton(
            icon: const Icon(Icons.mark_chat_read_outlined),
            onPressed: _markAllAsRead,
            tooltip: 'Tout marquer comme lu',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshNotifications,
        child: _notifications.isEmpty
            ? const Center(child: Text('Aucune notification.'))
            : ListView.separated(
                padding: const EdgeInsets.all(8.0),
                itemCount: _notifications.length,
                itemBuilder: (context, index) {
                  final notification = _notifications[index];
                  return _NotificationCard(
                    notification: notification,
                    onMarkAsRead: () => _markAsRead(notification.id),
                    onTap: () => _onNotificationTap(notification),
                  );
                },
                separatorBuilder: (context, index) => const SizedBox(height: 8),
              ),
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  final AppNotification notification;
  final VoidCallback onMarkAsRead;
  final VoidCallback? onTap;

  const _NotificationCard({
    required this.notification,
    required this.onMarkAsRead,
    this.onTap,
  });

  IconData _getIconForType(String type) {
    switch (type.toUpperCase()) {
      case 'APPOINTMENT':
        return Icons.calendar_today_outlined;
      case 'EMERGENCY':
        return Icons.warning_amber_rounded;
      case 'SYSTEM':
        return Icons.settings_outlined;
      default:
        return Icons.notifications_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isUnread = !notification.read;

    return Card(
      elevation: isUnread ? 2.0 : 0.5,
      color: isUnread ? theme.colorScheme.surface : theme.colorScheme.surface.withValues(alpha: 0.6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isUnread ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.1) : Colors.transparent,
          child: Icon(
            _getIconForType(notification.type),
            color: isUnread ? Theme.of(context).colorScheme.primary : Theme.of(context).textTheme.bodySmall?.color,
          ),
        ),
        title: Text(notification.title, style: TextStyle(fontWeight: isUnread ? FontWeight.bold : FontWeight.normal)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(notification.message),
              const SizedBox(height: 8),
              Text(
                '${notification.typeDisplay} • ${notification.timeAgo}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        trailing: isUnread
            ? IconButton(
                icon: const Icon(Icons.check_circle_outline, color: Colors.green),
                onPressed: onMarkAsRead,
                tooltip: 'Marquer comme lu',
              )
            : null,
        onTap: onTap,
      ),
    );
  }
}
