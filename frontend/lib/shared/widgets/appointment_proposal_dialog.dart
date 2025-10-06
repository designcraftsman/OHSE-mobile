import 'package:flutter/material.dart';
import 'package:oshapp/shared/models/appointment.dart';

class AppointmentProposalDialog extends StatefulWidget {
  final Appointment appointment;

  const AppointmentProposalDialog({
    super.key,
    required this.appointment,
  });

  @override
  State<AppointmentProposalDialog> createState() =>
      _AppointmentProposalDialogState();
}

class _AppointmentProposalDialogState extends State<AppointmentProposalDialog> {
  final _formKey = GlobalKey<FormState>();
  final _motifController = TextEditingController();

  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  String _selectedType = 'PERIODIQUE';
  String _visitMode = 'IN_PERSON'; // IN_PERSON | REMOTE

  final List<String> _appointmentTypes = [
    'EMBAUCHE',
    'PERIODIQUE',
    'REPRISE',
    'SPONTANEE',
    'SURVEILLANCE_PARTICULIERE',
    'SPECIALISEE',
    'TELECONSULTATION',
  ];

  @override
  void initState() {
    super.initState();
    // Initialiser avec la date demandée + 1 jour par défaut
    final baseDate = widget.appointment.requestedDateEmployee ?? DateTime.now();
    _selectedDate = baseDate.add(const Duration(days: 1));
    _selectedTime = TimeOfDay.fromDateTime(_selectedDate!);
  }

  @override
  void dispose() {
    _motifController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: Colors.red,
                ),
          ),
          child: child!,
        );
      },
    );

    if (date != null) {
      setState(() {
        _selectedDate = date;
      });
    }
  }

  Future<void> _selectTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? const TimeOfDay(hour: 9, minute: 0),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: Colors.red,
                ),
          ),
          child: child!,
        );
      },
    );

    if (time != null) {
      setState(() {
        _selectedTime = time;
      });
    }
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      if (_selectedDate == null || _selectedTime == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Veuillez sélectionner une date et une heure'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      final proposedDateTime = DateTime(
        _selectedDate!.year,
        _selectedDate!.month,
        _selectedDate!.day,
        _selectedTime!.hour,
        _selectedTime!.minute,
      );

      Navigator.of(context).pop({
        'proposedDate': proposedDateTime,
        'reason': _motifController.text.trim(),
        'type': _selectedType,
        'visitMode': _visitMode,
      });
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Sélectionner une date';
    return '${date.day}/${date.month}/${date.year}';
  }

  String _formatTime(TimeOfDay? time) {
    if (time == null) return 'Sélectionner une heure';
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  String _getTypeDisplay(String type) {
    switch (type) {
      case 'EMBAUCHE':
        return 'Visite d\'embauche';
      case 'PERIODIQUE':
        return 'Visite périodique';
      case 'REPRISE':
        return 'Visite de reprise';
      case 'SPONTANEE':
        return 'Visite spontanée';
      case 'SURVEILLANCE_PARTICULIERE':
        return 'Surveillance particulière';
      case 'SPECIALISEE':
        return 'Visite spécialisée';
      case 'TELECONSULTATION':
        return 'Téléconsultation';
      default:
        return type;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 600),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // En-tête
                Row(
                  children: [
                    const Icon(
                      Icons.schedule,
                      color: Colors.red,
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Proposer un nouveau créneau',
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.red,
                                ),
                          ),
                          Text(
                            'Pour ${widget.appointment.employeeEmail}',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: Colors.grey[600],
                                ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Demande originale
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Demande originale :',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Date souhaitée : ${_formatDate(widget.appointment.requestedDateEmployee)}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      Text(
                        'Type : ${_getTypeDisplay(widget.appointment.type)}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Sélection de date
                Text(
                  'Nouvelle date proposée',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: _selectDate,
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey[300]!),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.calendar_today,
                                  color: Colors.red),
                              const SizedBox(width: 12),
                              Text(_formatDate(_selectedDate)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: InkWell(
                        onTap: _selectTime,
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey[300]!),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.access_time,
                                  color: Colors.red),
                              const SizedBox(width: 12),
                              Text(_formatTime(_selectedTime)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Type de visite
                Text(
                  'Type de visite',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _selectedType,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                  ),
                  items: _appointmentTypes.map((type) {
                    return DropdownMenuItem(
                      value: type,
                      child: Text(_getTypeDisplay(type)),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedType = value;
                      });
                    }
                  },
                ),
                const SizedBox(height: 16),

                // Mode de visite
                Text(
                  'Mode de visite',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _visitMode,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                  ),
                  items: const [
                    DropdownMenuItem(
                        value: 'IN_PERSON', child: Text('Présentiel')),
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

                // Motif/Commentaire
                Text(
                  'Motif ou commentaire',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _motifController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText:
                        'Expliquez pourquoi vous proposez ce nouveau créneau...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding: const EdgeInsets.all(16),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Veuillez saisir un motif';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),

                // Boutons d'action
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Annuler'),
                    ),
                    const SizedBox(width: 16),
                    ElevatedButton(
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 12),
                      ),
                      child: const Text('Proposer ce créneau'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
