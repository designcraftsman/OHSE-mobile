import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:oshapp/shared/services/api_service.dart';
import 'package:oshapp/shared/services/auth_service.dart';
import 'package:oshapp/shared/models/appointment_request.dart';
import 'package:animated_background/animated_background.dart';

class RequestAppointmentScreen extends StatefulWidget {
  const RequestAppointmentScreen({super.key});

  @override
  RequestAppointmentScreenState createState() =>
      RequestAppointmentScreenState();
}

class RequestAppointmentScreenState extends State<RequestAppointmentScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  final _reasonController = TextEditingController();
  final _notesController = TextEditingController();
  String _visitMode = 'IN_PERSON';
  bool _isLoading = false;

  @override
  void dispose() {
    _reasonController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _pickTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  void _submitRequest() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedDate == null || _selectedTime == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Veuillez sélectionner une date et une heure.')),
        );
        return;
      }

      setState(() {
        _isLoading = true;
      });

      final authProvider = Provider.of<AuthService>(context, listen: false);
      final user = authProvider.user;

      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erreur: Utilisateur non authentifié.')),
        );
        setState(() {
          _isLoading = false;
        });
        return;
      }

      final requestedDateTime = DateTime(
        _selectedDate!.year,
        _selectedDate!.month,
        _selectedDate!.day,
        _selectedTime!.hour,
        _selectedTime!.minute,
      );

      final request = AppointmentRequest(
        employeeId: int.parse(user.id),
        motif: _reasonController.text,
        notes: _notesController.text,
        requestedDateEmployee: requestedDateTime.toIso8601String(),
        visitMode: _visitMode,
      );

      try {
        final apiService = Provider.of<ApiService>(context, listen: false);
        final newAppointment = await apiService.createAppointment(request);

        // Notify N+1 and N+2 managers about this appointment request
        try {
          final managerIds = <int>{};
          final n1Id = int.tryParse(user.n1?.id ?? '');
          final n2Id = int.tryParse(user.n2?.id ?? '');
          if (n1Id != null) managerIds.add(n1Id);
          if (n2Id != null) managerIds.add(n2Id);
          if (managerIds.isNotEmpty) {
            final employeeName =
                user.employee?.fullName ?? user.username ?? user.email;
            await apiService.sendAppointmentNotification(
              appointmentId: newAppointment.id,
              notificationType: 'APPOINTMENT',
              recipientIds: managerIds.toList(),
              customMessage:
                  'Nouvelle demande de rendez-vous par $employeeName',
            );
          }
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                  content: Text('Notification non envoyée aux managers: $e')),
            );
          }
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Demande de rendez-vous envoyée avec succès.')),
          );
          Navigator.of(context).pop();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text('Erreur lors de l\'envoi de la demande: $e')),
          );
        }
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Demander un Rendez-vous')),
      body: AnimatedBackground(
        behaviour: RandomParticleBehaviour(
          options: ParticleOptions(
            baseColor: Colors.red.shade700,
            spawnOpacity: 0.0,
            opacityChangeRate: 0.25,
            minOpacity: 0.1,
            maxOpacity: 0.3,
            particleCount: 70,
            spawnMaxRadius: 15.0,
            spawnMinRadius: 10.0,
            spawnMaxSpeed: 50.0,
            spawnMinSpeed: 30,
          ),
        ),
        vsync: this,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Container(
              padding: const EdgeInsets.all(32.0),
              constraints: const BoxConstraints(maxWidth: 400),
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(230),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withAlpha(25),
                      blurRadius: 20,
                      spreadRadius: 5)
                ],
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _reasonController,
                      decoration: const InputDecoration(labelText: 'Motif'),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Veuillez entrer un motif';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _notesController,
                      decoration: const InputDecoration(
                          labelText: 'Notes (facultatif)'),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _visitMode,
                      decoration:
                          const InputDecoration(labelText: 'Mode de visite'),
                      items: const [
                        DropdownMenuItem(
                            value: 'IN_PERSON', child: Text('Sur site')),
                        DropdownMenuItem(
                            value: 'REMOTE', child: Text('À distance')),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _visitMode = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    ListTile(
                      title: const Text('Date souhaitée'),
                      subtitle: Text(_selectedDate == null
                          ? 'Aucune date sélectionnée'
                          : DateFormat.yMMMd('fr_FR').format(_selectedDate!)),
                      trailing:
                          const Icon(Icons.calendar_today, color: Colors.red),
                      onTap: () => _pickDate(context),
                    ),
                    const Divider(),
                    ListTile(
                      title: const Text('Heure souhaitée'),
                      subtitle: Text(_selectedTime == null
                          ? 'Aucune heure sélectionnée'
                          : _selectedTime!.format(context)),
                      trailing:
                          const Icon(Icons.access_time, color: Colors.red),
                      onTap: () => _pickTime(context),
                    ),
                    const SizedBox(height: 32),
                    _isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : ElevatedButton(
                            onPressed: _submitRequest,
                            child: const Text('Envoyer la Demande'),
                          ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
