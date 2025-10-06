import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/appointment.dart';
import '../config/app_theme.dart';

class AppointmentCard extends StatelessWidget {
  final Appointment appointment;
  final VoidCallback? onConfirm;
  final VoidCallback? onPropose;
  final VoidCallback? onCancel;

  const AppointmentCard({
    super.key,
    required this.appointment,
    this.onConfirm,
    this.onPropose,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reason = appointment.reason;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header avec nom et statut
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              appointment.employeeName,
                              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (appointment.obligatory) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.red.withAlpha(38),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'OBLIGATOIRE',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.red[700],
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        appointment.employeeEmail,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.textTheme.bodySmall?.color?.withAlpha(179),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                _buildStatusChip(context, appointment),
              ],
            ),
            const SizedBox(height: 12),
            
            // Type et mode de visite
            Row(
              children: [
                Expanded(
                  child: _buildInfoRow(context, Icons.category_outlined, 'Type', appointment.typeDisplay),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildInfoRow(context, Icons.meeting_room_outlined, 'Mode', appointment.visitModeDisplay),
                ),
              ],
            ),
            const SizedBox(height: 8),
            
            // Motif
            _buildInfoRow(context, Icons.help_outline, 'Motif', reason ?? 'Non spécifié'),
            const SizedBox(height: 8),
            
            // Personnel médical
            if (appointment.nurse != null || appointment.doctor != null) ...[
              Row(
                children: [
                  if (appointment.nurse != null)
                    Expanded(
                      child: _buildInfoRow(
                        context, 
                        Icons.local_hospital_outlined, 
                        'Infirmier(e)', 
                        '${appointment.nurse!.employee?.firstName ?? ''} ${appointment.nurse!.employee?.lastName ?? ''}'.trim()
                      ),
                    ),
                  if (appointment.nurse != null && appointment.doctor != null)
                    const SizedBox(width: 16),
                  if (appointment.doctor != null)
                    Expanded(
                      child: _buildInfoRow(
                        context, 
                        Icons.medical_services_outlined, 
                        'Médecin', 
                        '${appointment.doctor!.employee?.firstName ?? ''} ${appointment.doctor!.employee?.lastName ?? ''}'.trim()
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
            ],
            
            // Dates
            _buildInfoRow(context, Icons.event_note_rounded, 'Date demandée', _formatDateTime(appointment.requestedDateEmployee)),
            if (appointment.proposedDate != null)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: _buildInfoRow(context, Icons.event_repeat_rounded, 'Date proposée', _formatDateTime(appointment.proposedDate)),
              ),
            if (appointment.appointmentDate != null)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: _buildInfoRow(context, Icons.event_available_rounded, 'Date confirmée', _formatDateTime(appointment.appointmentDate)),
              ),
            const SizedBox(height: 16),
            _buildActionButtons(context),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    final actions = <Widget>[];

    if (onConfirm != null) {
      actions.add(
        ElevatedButton.icon(
          icon: const Icon(Icons.check, size: 16),
          label: const Text('Confirmer'),
          onPressed: onConfirm,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
          ),
        ),
      );
    }

    if (onPropose != null) {
      actions.add(
        OutlinedButton.icon(
          icon: const Icon(Icons.edit_calendar_outlined, size: 16),
          label: const Text('Proposer'),
          onPressed: onPropose,
        ),
      );
    }

    if (onCancel != null) {
      actions.add(
        TextButton.icon(
          icon: const Icon(Icons.cancel_outlined, size: 16),
          label: const Text('Annuler'),
          onPressed: onCancel,
          style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
        ),
      );
    }

    if (actions.isEmpty) {
      return const SizedBox.shrink();
    }

    return Wrap(
      spacing: 8.0,
      runSpacing: 8.0,
      alignment: WrapAlignment.end,
      children: actions,
    );
  }

  Widget _buildInfoRow(BuildContext context, IconData icon, String label, String value) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: theme.textTheme.bodySmall?.color?.withAlpha(179)),
        const SizedBox(width: 8),
        Text('$label: ', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
        Expanded(child: Text(value, style: theme.textTheme.bodyMedium)),
      ],
    );
  }

  Widget _buildStatusChip(BuildContext context, Appointment appointment) {
    final theme = Theme.of(context);
    final label = appointment.statusUiDisplay;
    final color = appointment.statusColor;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(38),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: theme.textTheme.bodySmall?.copyWith(
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  String _formatDateTime(DateTime? date) {
    if (date == null) return 'N/A';
    return DateFormat('dd MMM yyyy à HH:mm', 'fr_FR').format(date);
  }
}
