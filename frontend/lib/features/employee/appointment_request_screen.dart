import 'package:flutter/material.dart';
import 'package:oshapp/shared/services/api_service.dart';
import 'package:oshapp/shared/models/appointment.dart';
import 'package:oshapp/shared/models/appointment_request.dart' as api_request;
import 'package:intl/intl.dart';
import 'package:oshapp/shared/services/auth_service.dart';
import 'package:provider/provider.dart';

class AppointmentRequestScreen extends StatefulWidget {
  const AppointmentRequestScreen({super.key});

  @override
  State<AppointmentRequestScreen> createState() => _AppointmentRequestScreenState();
}

class _AppointmentRequestScreenState extends State<AppointmentRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime? _preferredDate;
  TimeOfDay? _preferredTime;
  String _visitMode = 'IN_PERSON';
  bool _isLoading = false;

  @override
  void dispose() {
    _reasonController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final theme = Theme.of(context);
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
      builder: (context, child) {
        return Theme(
          data: theme.copyWith(
            colorScheme: theme.colorScheme.copyWith(
              primary: theme.colorScheme.primary,
              onPrimary: theme.colorScheme.onPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _preferredDate = picked;
      });
    }
  }

  Future<void> _selectTime() async {
    final theme = Theme.of(context);
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: theme.copyWith(
            colorScheme: theme.colorScheme.copyWith(
              primary: theme.colorScheme.primary,
              onPrimary: theme.colorScheme.onPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _preferredTime = picked;
      });
    }
  }

  Future<void> _submitRequest() async {
    if (!_formKey.currentState!.validate()) return;
    if (_preferredDate == null || _preferredTime == null) {
      _showErrorSnackBar('Veuillez sélectionner une date et une heure');
      return;
    }

    if (_reasonController.text.trim().isEmpty) {
      _showErrorSnackBar('Veuillez préciser le motif de votre demande');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final apiService = Provider.of<ApiService>(context, listen: false);
    final authProvider = Provider.of<AuthService>(context, listen: false);
    final user = authProvider.user;

    try {
      final appointmentDateTime = DateTime(
        _preferredDate!.year,
        _preferredDate!.month,
        _preferredDate!.day,
        _preferredTime!.hour,
        _preferredTime!.minute,
      );

      if (appointmentDateTime.isBefore(DateTime.now())) {
        _showErrorSnackBar('La date sélectionnée ne peut pas être dans le passé.');
        setState(() => _isLoading = false);
        return;
      }

      // Create the request object using the correct model
      final request = api_request.AppointmentRequest(
        motif: _reasonController.text,
        notes: _notesController.text,
        requestedDateEmployee: appointmentDateTime.toIso8601String(),
        visitMode: _visitMode,
        // type: 'SPONTANEOUS',
        employeeId: int.parse(user!.id),
      );

      final newAppointment = await apiService.createAppointment(request);

      // Notify N+1 and N+2 managers about this appointment request
      try {
        final managerIds = <int>{};
        final n1IdStr = user?.n1?.id;
        final n2IdStr = user?.n2?.id;
        if (n1IdStr != null && n1IdStr.isNotEmpty) {
          final n1Id = int.tryParse(n1IdStr);
          if (n1Id != null) managerIds.add(n1Id);
        }
        if (n2IdStr != null && n2IdStr.isNotEmpty) {
          final n2Id = int.tryParse(n2IdStr);
          if (n2Id != null) managerIds.add(n2Id);
        }
        if (managerIds.isNotEmpty) {
          final employeeName = user?.employee?.fullName ?? user?.username ?? user?.email ?? 'Employé';
          final msg = 'Nouvelle demande de rendez-vous par $employeeName';
          await apiService.sendAppointmentNotification(
            appointmentId: newAppointment.id,
            notificationType: 'APPOINTMENT',
            recipientIds: managerIds.toList(),
            customMessage: msg,
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Notification non envoyée aux managers: ${e.toString()}'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }

      if (mounted) {
        await _showSuccessDialog(newAppointment);
        if (mounted) {
          Navigator.of(context).pop();
        }
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar('Erreur lors de la soumission: ${e.toString()}');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Theme.of(context).colorScheme.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _showSuccessDialog(Appointment appointment) async {
    final theme = Theme.of(context);
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Icon(Icons.check_circle, color: theme.colorScheme.primary, size: 28),
              const SizedBox(width: 10),
              Text('Demande Envoyée', style: theme.textTheme.titleLarge),
            ],
          ),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text(
                  'Votre demande de rendez-vous a été transmise avec succès.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 20),
                _buildInfoCard(theme, appointment),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Fermer'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }
  
  Widget _buildInfoCard(ThemeData theme, Appointment appointment) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 0,
      color: theme.colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Détails du RDV', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const Divider(height: 20),
            _buildDetailRow(theme, Icons.person_outline, 'Patient', appointment.employeeName),
            _buildDetailRow(theme, Icons.medical_services_outlined, 'Type', appointment.type),
            _buildDetailRow(theme, Icons.calendar_today_outlined, 'Date', appointment.appointmentDate != null ? DateFormat.yMMMMEEEEd('fr_FR').format(appointment.appointmentDate!) : 'Non définie'),
            _buildDetailRow(theme, Icons.access_time_outlined, 'Heure', appointment.appointmentDate != null ? DateFormat.Hm('fr_FR').format(appointment.appointmentDate!) : 'Non définie'),
            _buildDetailRow(theme, Icons.info_outline, 'Statut', appointment.status),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(ThemeData theme, IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Text('$label:', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(width: 8),
          Expanded(child: Text(value, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouvelle Demande de RDV'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Motif de la visite', style: theme.textTheme.titleLarge),
              const SizedBox(height: 8),
              TextFormField(
                controller: _reasonController,
                decoration: const InputDecoration(
                  hintText: 'Ex: Visite médicale périodique, douleur au dos...',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Le motif est obligatoire.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              Text('Date et heure souhaitées', style: theme.textTheme.titleLarge),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: _selectDate,
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Date',
                          prefixIcon: Icon(Icons.calendar_today),
                          border: OutlineInputBorder(),
                        ),
                        child: Text(_preferredDate != null
                            ? DateFormat.yMd('fr_FR').format(_preferredDate!)
                            : 'Sélectionner'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: InkWell(
                      onTap: _selectTime,
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Heure',
                          prefixIcon: Icon(Icons.access_time),
                          border: OutlineInputBorder(),
                        ),
                        child: Text(_preferredTime != null
                            ? _preferredTime!.format(context)
                            : 'Sélectionner'),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              Text('Notes supplémentaires (optionnel)', style: theme.textTheme.titleLarge),
              const SizedBox(height: 8),
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  hintText: 'Ex: Notes pour le médecin',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 24),

              Text('Mode de visite', style: theme.textTheme.titleLarge),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _visitMode,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'IN_PERSON', child: Text('Sur site')),
                  DropdownMenuItem(value: 'REMOTE', child: Text('À distance')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _visitMode = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 24),

              _buildSubmitButton(theme),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSubmitButton(ThemeData theme) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          textStyle: theme.textTheme.titleMedium,
        ),
        onPressed: _isLoading ? null : _submitRequest,
        child: _isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: Colors.white,
                ),
              )
            : const Text('Envoyer la Demande'),
      ),
    );
  }
} 