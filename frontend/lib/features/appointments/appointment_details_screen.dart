import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:oshapp/shared/models/appointment.dart';

class AppointmentDetailsScreen extends StatelessWidget {
  final Appointment appointment;
  
  const AppointmentDetailsScreen({super.key, required this.appointment});
  
  String _formatDate(DateTime? date) {
    if (date == null) return 'Non spécifié';
    return DateFormat('dd/MM/yyyy HH:mm').format(date.toLocal());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: Text('RDV #${appointment.id}'),
        backgroundColor: appointment.statusColor.withOpacity(0.1),
        foregroundColor: appointment.statusColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section Statut et Type
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info_outline, color: theme.primaryColor),
                        const SizedBox(width: 8),
                        Text(
                          'Informations Générales',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildInfoRow('Statut', appointment.statusUiDisplay, 
                        color: appointment.statusColor),
                    _buildInfoRow('Type', appointment.typeDisplay),
                    _buildInfoRow('Mode de visite', appointment.visitModeDisplay),
                    if (appointment.obligatory)
                      _buildInfoRow('Obligatoire', 'Oui', 
                          color: Colors.red, icon: Icons.warning),
                    if (appointment.priority != null)
                      _buildInfoRow('Priorité', appointment.priority!),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            
            // Section Employé
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.person_outline, color: theme.primaryColor),
                        const SizedBox(width: 8),
                        Text(
                          'Informations Employé',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildInfoRow('Nom', appointment.employeeName),
                    _buildInfoRow('Email', appointment.employeeEmail),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            
            // Section Personnel Médical
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.medical_services, color: theme.primaryColor),
                        const SizedBox(width: 8),
                        Text(
                          'Personnel Médical',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (appointment.nurse != null)
                      _buildInfoRow('Infirmier(e)', 
                          '${appointment.nurse!.employee?.firstName ?? ''} ${appointment.nurse!.employee?.lastName ?? ''}'.trim(),
                          subInfo: appointment.nurse!.email),
                    if (appointment.doctor != null)
                      _buildInfoRow('Médecin', 
                          '${appointment.doctor!.employee?.firstName ?? ''} ${appointment.doctor!.employee?.lastName ?? ''}'.trim(),
                          subInfo: appointment.doctor!.email),
                    if (appointment.nurse == null && appointment.doctor == null)
                      _buildInfoRow('Personnel assigné', 'Non assigné',
                          color: Colors.orange),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            
            // Section Dates
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.calendar_today, color: theme.primaryColor),
                        const SizedBox(width: 8),
                        Text(
                          'Dates',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (appointment.requestedDateEmployee != null)
                      _buildInfoRow('Date demandée par l\'employé', 
                          _formatDate(appointment.requestedDateEmployee)),
                    if (appointment.proposedDate != null)
                      _buildInfoRow('Date proposée', 
                          _formatDate(appointment.proposedDate)),
                    if (appointment.appointmentDate != null)
                      _buildInfoRow('Date confirmée', 
                          _formatDate(appointment.appointmentDate),
                          color: Colors.green),
                    _buildInfoRow('Créé le', _formatDate(appointment.createdAt)),
                    if (appointment.updatedAt != null)
                      _buildInfoRow('Modifié le', _formatDate(appointment.updatedAt)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            
            // Section Détails
            if (appointment.location != null || appointment.reason != null || 
                appointment.motif != null || appointment.notes != null || 
                appointment.comments != null || appointment.cancellationReason != null)
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.description, color: theme.primaryColor),
                          const SizedBox(width: 8),
                          Text(
                            'Détails',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (appointment.location != null && appointment.location!.isNotEmpty)
                        _buildInfoRow('Lieu', appointment.location!),
                      if (appointment.reason != null && appointment.reason!.isNotEmpty)
                        _buildInfoRow('Raison', appointment.reason!),
                      if (appointment.motif != null && appointment.motif!.isNotEmpty)
                        _buildInfoRow('Motif', appointment.motif!),
                      if (appointment.notes != null && appointment.notes!.isNotEmpty)
                        _buildInfoRow('Notes', appointment.notes!),
                      if (appointment.comments != null && appointment.comments!.isNotEmpty)
                        _buildInfoRow('Commentaires', appointment.comments!),
                      if (appointment.cancellationReason != null && 
                          appointment.cancellationReason!.isNotEmpty && 
                          appointment.cancellationReason != 'Aucune raison d\'annulation')
                        _buildInfoRow('Raison d\'annulation', 
                            appointment.cancellationReason!,
                            color: Colors.red),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),
            
            // Section Préférences
            if (appointment.preferredTimeSlots != null || 
                appointment.flexibleSchedule != null ||
                appointment.workflowStep != null)
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.settings, color: theme.primaryColor),
                          const SizedBox(width: 8),
                          Text(
                            'Préférences et Workflow',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (appointment.preferredTimeSlots != null && 
                          appointment.preferredTimeSlots!.isNotEmpty)
                        _buildInfoRow('Créneaux préférés', 
                            appointment.preferredTimeSlots!.join(', ')),
                      if (appointment.flexibleSchedule != null)
                        _buildInfoRow('Planning flexible', 
                            appointment.flexibleSchedule! ? 'Oui' : 'Non'),
                      if (appointment.workflowStep != null)
                        _buildInfoRow('Étape du workflow', 
                            appointment.workflowStep!),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),
            
            // Section Créé par
            if (appointment.createdBy != null)
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.account_circle, color: theme.primaryColor),
                          const SizedBox(width: 8),
                          Text(
                            'Créé par',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildInfoRow('Nom', 
                          '${appointment.createdBy!.employee?.firstName ?? ''} ${appointment.createdBy!.employee?.lastName ?? ''}'.trim()),
                      _buildInfoRow('Email', appointment.createdBy!.email),
                      if (appointment.createdBy!.roles.isNotEmpty)
                        _buildInfoRow('Rôle', 
                            appointment.createdBy!.roles.first),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildInfoRow(String label, String value, 
      {Color? color, IconData? icon, String? subInfo}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[  
            Icon(icon, size: 20, color: color ?? Colors.grey[600]),
            const SizedBox(width: 8),
          ],
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    color: color ?? Colors.black87,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (subInfo != null)
                  Text(
                    subInfo,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[500],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
