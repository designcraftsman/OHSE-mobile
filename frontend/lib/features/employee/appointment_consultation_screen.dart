import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:oshapp/shared/models/appointment.dart';

class AppointmentConsultationScreen extends StatelessWidget {
  final Appointment appointment;

  const AppointmentConsultationScreen({super.key, required this.appointment});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Détails du Rendez-vous'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(theme),
            const SizedBox(height: 24),
            _buildInfoCard(theme),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          appointment.type,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Chip(
          label: Text(appointment.statusUiDisplay),
          backgroundColor: appointment.statusColor.withValues(alpha: 0.2),
          labelStyle: theme.textTheme.labelLarge?.copyWith(
            color: appointment.statusColor,
            fontWeight: FontWeight.bold,
          ),
          side: BorderSide.none,
        ),
      ],
    );
  }

  Widget _buildInfoCard(ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildInfoRow(theme, Icons.calendar_today, 'Date Confirmée',
                _formatDate(appointment.appointmentDate)),
            _buildInfoRow(theme, Icons.schedule, 'Date Proposée',
                _formatDate(appointment.proposedDate)),
            _buildInfoRow(theme, Icons.edit_calendar_outlined, 'Date Demandée',
                _formatDate(appointment.requestedDateEmployee)),
            _buildInfoRow(
                theme,
                Icons.medical_services_outlined,
                'Médecin',
                appointment.doctor?.employee?.fullName ?? 'Nom non disponible'),
            _buildInfoRow(
                theme,
                Icons.person_outline,
                'Infirmier/ère',
                appointment.nurse?.employee?.fullName ?? 'Non assigné'),
            _buildInfoRow(theme, Icons.notes_outlined, 'Motif/Raison',
                appointment.motif ?? 'Aucun motif renseigné'),
            _buildInfoRow(theme, Icons.comment_outlined, 'Notes',
                appointment.notes ?? 'Aucune note'),
            _buildInfoRow(theme, Icons.notes_outlined, 'Raison d\'annulation de la demande:',
                appointment.cancellationReason ?? 'Aucune raison d\'annulation'),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(ThemeData theme, IconData icon, String label, String value) {
    if (value.isEmpty || value == 'Date non spécifiée' || value.trim() == 'Non assigné') {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: theme.colorScheme.primary, size: 20),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: theme.textTheme.bodyLarge,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Date non spécifiée';
    return DateFormat('EEEE d MMMM yyyy à HH:mm', 'fr_FR').format(date);
  }
}