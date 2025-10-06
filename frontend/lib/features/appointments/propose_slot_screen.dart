import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:oshapp/shared/services/api_service.dart';
import 'package:oshapp/shared/models/appointment.dart';
import 'package:provider/provider.dart';
import 'package:oshapp/shared/widgets/app_logo.dart';

class ProposeSlotScreen extends StatefulWidget {
  final Appointment appointment;
  final bool isEdit;

  const ProposeSlotScreen({
    super.key,
    required this.appointment,
    this.isEdit = false,
  });

  @override
  State<ProposeSlotScreen> createState() => _ProposeSlotScreenState();
}

class _ProposeSlotScreenState extends State<ProposeSlotScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  final _locationController = TextEditingController();

  DateTime? _proposedDate;
  TimeOfDay? _proposedTime;
  String _selectedType = '';
  String _selectedAction = 'CONFIRM'; // CONFIRM ou PROPOSE
  bool _isLoading = false;
  String _visitMode = 'IN_PERSON'; // IN_PERSON | REMOTE

  final List<Map<String, String>> _appointmentTypes = [
    {'value': 'VISITE_SPONTANEE', 'label': 'Visite spontanée'},
    {'value': 'VISITE_CONTROLE', 'label': 'Visite de contrôle'},
    {'value': 'VISITE_URGENCE', 'label': 'Visite d\'urgence'},
    {'value': 'VISITE_SUIVI', 'label': 'Visite de suivi'},
    {'value': 'EMBAUCHE', 'label': 'Visite d\'embauche'},
    {'value': 'REPRISE', 'label': 'Visite de reprise'},
    {'value': 'PERIODIQUE', 'label': 'Visite périodique'},
    {'value': 'TELECONSULTATION', 'label': 'Téléconsultation'},
    {'value': 'POSTE', 'label': 'Visite de poste'},
    {
      'value': 'SURVEILLANCE_PARTICULIERE',
      'label': 'Surveillance particulière'
    },
    {'value': 'SPECIALISEE', 'label': 'Visite spécialisée'},
  ];

  @override
  void initState() {
    super.initState();
    _initializeForm();
  }

  void _initializeForm() {
    _selectedType = widget.appointment.type;
    _locationController.text =
        widget.appointment.location ?? 'Infirmerie - Bâtiment A';

    if (widget.isEdit && widget.appointment.proposedDate != null) {
      _proposedDate = widget.appointment.proposedDate;
      _proposedTime = TimeOfDay.fromDateTime(widget.appointment.proposedDate!); 
      _selectedAction = 'PROPOSE';
    } else if (widget.appointment.requestedDateEmployee != null) {
      _proposedDate = widget.appointment.requestedDateEmployee;
      _proposedTime =
          TimeOfDay.fromDateTime(widget.appointment.requestedDateEmployee!); 
      _selectedAction = 'CONFIRM';
    }

    if (widget.appointment.notes != null) {
      _notesController.text = widget.appointment.notes!;
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _proposedDate ?? DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (picked != null) {
      setState(() {
        _proposedDate = picked;
      });
    }
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _proposedTime ?? const TimeOfDay(hour: 9, minute: 0),
    );
    if (picked != null) {
      setState(() {
        _proposedTime = picked;
      });
    }
  }

  Future<void> _submitProposal() async {
    if (!_formKey.currentState!.validate()) return;

    if (_proposedDate == null || _proposedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez sélectionner une date et une heure.')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final finalDate = DateTime(
        _proposedDate!.year,
        _proposedDate!.month,
        _proposedDate!.day,
        _proposedTime!.hour,
        _proposedTime!.minute,
      );

      if (_selectedAction == 'CONFIRM') {
        await Provider.of<ApiService>(context, listen: false)
            .confirmAppointment(widget.appointment.id);
      } else {
        await Provider.of<ApiService>(context, listen: false)
            .proposeAppointmentSlot(
          appointmentId: widget.appointment.id,
          proposedDate: finalDate,
          comments: _notesController.text,
          visitMode: _visitMode,
        );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Opération effectuée avec succès!')),
      );
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    } finally {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Gérer la demande'),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF333333),
        elevation: 1,
        shadowColor: Colors.black.withOpacity(0.1),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AppLogo(height: 80),
                const SizedBox(height: 24),
                _buildRequestDetails(),
                const SizedBox(height: 24),
                _buildActionSelection(),
                const SizedBox(height: 24),
                _buildProposalForm(),
                const SizedBox(height: 32),
                _buildSubmitButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFF8B4A6B), size: 20),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black54,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestDetails() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF8B4A6B).withOpacity(0.1),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.person_outline, color: Color(0xFF8B4A6B), size: 28),
              SizedBox(width: 12),
              Text(
                'Détails de la demande',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Color(0xFF8B4A6B),
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          _buildInfoRow(
            Icons.account_circle_outlined,
            'Salarié',
            widget.appointment.employeeName,
          ),
          _buildInfoRow(
            Icons.email_outlined,
            'Email',
            widget.appointment.employeeEmail,
          ),
          if (widget.appointment.requestedDateEmployee != null)
            _buildInfoRow(
              Icons.event_available_outlined,
              'Date souhaitée par le salarié',
              _formatDateTime(widget.appointment.requestedDateEmployee!),
            ),
          _buildInfoRow(
            Icons.category_outlined,
            'Type de visite demandé',
            _getAppointmentTypeLabel(widget.appointment.type),
          ),
          _buildInfoRow(
            Icons.info_outline,
            'Statut actuel',
            _getStatusLabel(widget.appointment.status),
          ),
        ],
      ),
    );
  }

  Widget _buildActionSelection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF8B4A6B).withOpacity(0.1),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.task_alt_outlined, color: Color(0xFF8B4A6B), size: 28),
              SizedBox(width: 12),
              Text(
                'Action à effectuer',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Color(0xFF8B4A6B),
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          RadioListTile<String>(
            title: const Text('Confirmer le créneau demandé'),
            subtitle: Text(widget.appointment.requestedDateEmployee != null
                ? 'Accepter la date/heure proposée par le salarié'
                : 'Aucune date spécifiée par le salarié'),
            value: 'CONFIRM',
            groupValue: _selectedAction,
            onChanged: widget.appointment.requestedDateEmployee != null
                ? (value) {
                    setState(() {
                      _selectedAction = value!;
                      if (widget.appointment.requestedDateEmployee != null) {
                        _proposedDate =
                            widget.appointment.requestedDateEmployee;
                        _proposedTime = TimeOfDay.fromDateTime(
                            widget.appointment.requestedDateEmployee!);
                      }
                    });
                  }
                : null,
            activeColor: const Color(0xFF8B4A6B),
          ),
          RadioListTile<String>(
            title: const Text('Proposer un autre créneau'),
            subtitle: const Text('Suggérer une date/heure alternative'),
            value: 'PROPOSE',
            groupValue: _selectedAction,
            onChanged: (value) {
              setState(() {
                _selectedAction = value!;
              });
            },
            activeColor: const Color(0xFF8B4A6B),
          ),
        ],
      ),
    );
  }

  Widget _buildProposalForm() {
    return AnimatedOpacity(
      opacity: _selectedAction == 'PROPOSE' ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 300),
      child: Visibility(
        visible: _selectedAction == 'PROPOSE',
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFF8B4A6B).withOpacity(0.1),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.edit_calendar_outlined, color: Color(0xFF8B4A6B), size: 28),
                  SizedBox(width: 12),
                  Text(
                    'Proposition de créneau',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Color(0xFF8B4A6B),
                    ),
                  ),
                ],
              ),
              const Divider(height: 24),

              // Date & Time Pickers
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: _selectDate,
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Date',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.calendar_today),
                        ),
                        child: Text(_proposedDate != null
                            ? DateFormat('dd/MM/yyyy').format(_proposedDate!)
                            : 'Choisir...'),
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
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.access_time),
                        ),
                        child: Text(_proposedTime != null
                            ? _proposedTime!.format(context)
                            : 'Choisir...'),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Type de visite
              DropdownButtonFormField<String>(
                value: _selectedType,
                decoration: const InputDecoration(
                  labelText: 'Type de visite',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: _appointmentTypes.map((type) {
                  return DropdownMenuItem(
                    value: type['value']!,
                    child: Text(type['label']!),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedType = value!;
                  });
                },
              ),
              const SizedBox(height: 16),

              // Mode de visite
              DropdownButtonFormField<String>(
                value: _visitMode,
                decoration: const InputDecoration(
                  labelText: 'Mode de visite',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.laptop_chromebook_outlined),
                ),
                items: const [
                  DropdownMenuItem(value: 'IN_PERSON', child: Text('Présentiel')),
                  DropdownMenuItem(value: 'REMOTE', child: Text('À distance')),
                ],
                onChanged: (value) {
                  setState(() {
                    _visitMode = value!;
                  });
                },
              ),
              const SizedBox(height: 16),

              // Notes
              TextFormField(
                controller: _notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Notes ou instructions',
                  border: OutlineInputBorder(),
                  hintText: 'Instructions, préparation...',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: const LinearGradient(
          colors: [Color(0xFF8B4A6B), Color(0xFFB8956A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: _isLoading ? null : _submitProposal,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: _isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Text(
                _selectedAction == 'CONFIRM'
                    ? 'Confirmer le Rendez-vous'
                    : 'Proposer ce Créneau',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
      ),
    );
  }

  String _getAppointmentTypeLabel(String type) {
    final typeMap = {
      for (var item in _appointmentTypes) item['value']!: item['label']!
    };
    return typeMap[type] ?? type;
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'DEMANDE':
        return 'En attente de traitement';
      case 'PROPOSE':
        return 'Créneau proposé';
      case 'CONFIRME':
        return 'Confirmé';
      case 'ANNULE':
        return 'Annulé';
      default:
        return status;
    }
  }

  String _formatDateTime(DateTime dateTime) {
    return DateFormat('dd/MM/yyyy à HH:mm').format(dateTime);
  }
}

class ProposeSlotScreenV2 extends StatefulWidget {
  final Appointment appointment;
  final bool isEdit;
  const ProposeSlotScreenV2({super.key, required this.appointment, this.isEdit = false});

  @override
  State<ProposeSlotScreenV2> createState() => _ProposeSlotScreenV2State();
}

class _ProposeSlotScreenV2State extends State<ProposeSlotScreenV2> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  final _locationController = TextEditingController();

  DateTime? _proposedDate;
  TimeOfDay? _proposedTime;
  String _selectedType = '';
  String _selectedAction = 'CONFIRM'; // CONFIRM ou PROPOSE
  bool _isLoading = false;
  String _visitMode = 'IN_PERSON'; // IN_PERSON | REMOTE

  final List<Map<String, String>> _appointmentTypes = [
    {'value': 'VISITE_SPONTANEE', 'label': 'Visite spontanée'},
    {'value': 'VISITE_CONTROLE', 'label': 'Visite de contrôle'},
    {'value': 'VISITE_URGENCE', 'label': 'Visite d\'urgence'},
    {'value': 'VISITE_SUIVI', 'label': 'Visite de suivi'},
    {'value': 'EMBAUCHE', 'label': 'Visite d\'embauche'},
    {'value': 'REPRISE', 'label': 'Visite de reprise'},
    {'value': 'PERIODIQUE', 'label': 'Visite périodique'},
    {'value': 'TELECONSULTATION', 'label': 'Téléconsultation'},
    {'value': 'POSTE', 'label': 'Visite de poste'},
    {
      'value': 'SURVEILLANCE_PARTICULIERE',
      'label': 'Surveillance particulière'
    },
    {'value': 'SPECIALISEE', 'label': 'Visite spécialisée'},
  ];

  @override
  void initState() {
    super.initState();
    _initializeForm();
  }

  void _initializeForm() {
    _selectedType = widget.appointment.type;
    _locationController.text =
        widget.appointment.location ?? 'Infirmerie - Bâtiment A';

    if (widget.isEdit && widget.appointment.proposedDate != null) {
      _proposedDate = widget.appointment.proposedDate;
      _proposedTime = TimeOfDay.fromDateTime(widget.appointment.proposedDate!);
      _selectedAction = 'PROPOSE';
    } else if (widget.appointment.requestedDateEmployee != null) {
      _proposedDate = widget.appointment.requestedDateEmployee;
      _proposedTime =
          TimeOfDay.fromDateTime(widget.appointment.requestedDateEmployee!);
      _selectedAction = 'CONFIRM';
    }

    if (widget.appointment.notes != null) {
      _notesController.text = widget.appointment.notes!;
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _proposedDate ?? DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (picked != null) {
      setState(() {
        _proposedDate = picked;
      });
    }
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _proposedTime ?? const TimeOfDay(hour: 9, minute: 0),
    );
    if (picked != null) {
      setState(() {
        _proposedTime = picked;
      });
    }
  }

  Future<void> _submitProposal() async {
    if (!_formKey.currentState!.validate()) return;

    if (_proposedDate == null || _proposedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner une date et une heure'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final proposedDateTime = DateTime(
        _proposedDate!.year,
        _proposedDate!.month,
        _proposedDate!.day,
        _proposedTime!.hour,
        _proposedTime!.minute,
      );

      final apiService = Provider.of<ApiService>(context, listen: false);

      if (_selectedAction == 'CONFIRM') {
        // The confirm action likely just confirms the original request.
        // If updating is needed, a different endpoint/method should be used.
        await apiService.confirmAppointment(widget.appointment.id);
      } else {
        await apiService.proposeAppointmentSlot(
          appointmentId: widget.appointment.id,
          proposedDate: proposedDateTime,
          comments: _notesController.text,
          visitMode: _visitMode,
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_selectedAction == 'CONFIRM'
                ? 'Rendez-vous confirmé avec succès !'
                : 'Créneau proposé avec succès !'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFF8E5EC),
              Color(0xFFE8D4E2),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header moderne avec logo et titre
              Container(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF8B4A6B)),
                    ),
                    const AppLogo(size: 40),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.isEdit ? 'Modifier la proposition' : 'Proposer un nouveau créneau',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF8B4A6B),
                            ),
                          ),
                          const Text(
                            'Traitement médical',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Contenu principal avec carte
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Card(
                    elevation: 8,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildWorkflowHeader(),
                            const SizedBox(height: 24),
                            _buildEmployeeInfo(),
                            const SizedBox(height: 24),
                            _buildRequestDetails(),
                            const SizedBox(height: 24),
                            _buildActionSelection(),
                            const SizedBox(height: 24),
                            _buildProposalForm(),
                            const SizedBox(height: 32),
                            _buildSubmitButton(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWorkflowHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF8B4A6B).withOpacity(0.05),
            const Color(0xFFB8956A).withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF8B4A6B).withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.medical_services, color: Color(0xFF8B4A6B), size: 24),
              SizedBox(width: 8),
              Text(
                'Workflow OSHapp - Étape 2',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF8B4A6B),
                  fontSize: 18,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Traitement médical de la demande',
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildWorkflowStep('1', 'Demande reçue', true),
              _buildWorkflowConnector(),
              _buildWorkflowStep('2', 'Traitement', true),
              _buildWorkflowConnector(),
              _buildWorkflowStep('3', 'Validation', false),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWorkflowStep(String number, String label, bool isActive) {
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: isActive ? const Color(0xFF8B4A6B) : Colors.grey[300],
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                number,
                style: TextStyle(
                  color: isActive ? Colors.white : Colors.grey[600],
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: isActive ? const Color(0xFF8B4A6B) : Colors.grey[600],
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildWorkflowConnector() {
    return Container(
      width: 20,
      height: 2,
      color: const Color(0xFF8B4A6B),
      margin: const EdgeInsets.only(bottom: 20),
    );
  }

  Widget _buildEmployeeInfo() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF8B4A6B).withOpacity(0.1),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.person_outline, color: Color(0xFF8B4A6B), size: 28),
              SizedBox(width: 12),
              Text(
                'Informations du salarié',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Color(0xFF8B4A6B),
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          _buildInfoRow(
            Icons.badge_outlined,
            'Nom',
            widget.appointment.employeeName,
          ),
          _buildInfoRow(
            Icons.email_outlined,
            'Email',
            widget.appointment.employeeEmail,
          ),
          _buildInfoRow(
            Icons.category_outlined,
            'Type de demande',
            widget.appointment.type == 'N/A' 
                ? 'Spontanée' 
                : _getAppointmentTypeLabel(widget.appointment.type),
          ),
          if (widget.appointment.motif != null &&
              widget.appointment.motif!.isNotEmpty)
            _buildInfoRow(
              Icons.description_outlined,
              'Motif',
              widget.appointment.motif!,
            ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey[700],
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: Color(0xFF2C3E50),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestDetails() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF8B4A6B).withOpacity(0.1),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.event_note, color: Color(0xFF8B4A6B), size: 28),
              SizedBox(width: 12),
              Text(
                'Détails de la demande',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Color(0xFF8B4A6B),
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          if (widget.appointment.requestedDateEmployee != null)
            _buildInfoRow(
              Icons.calendar_today_outlined,
              'Date souhaitée',
              _formatDateTime(widget.appointment.requestedDateEmployee!),
            ),
          _buildInfoRow(
            Icons.info_outline,
            'Statut',
            _getStatusLabel(widget.appointment.status),
          ),
          _buildInfoRow(
            Icons.access_time_outlined,
            'Demande créée le',
            _formatDateTime(widget.appointment.createdAt),
          ),
        ],
      ),
    );
  }

  Widget _buildActionSelection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF8B4A6B).withValues(alpha: 0.1),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.medical_services_outlined, color: Color(0xFF8B4A6B), size: 28),
              SizedBox(width: 12),
              Text(
                'Action à effectuer',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Color(0xFF8B4A6B),
                ),
              ),
            ],
          ),
          const Divider(height: 24),
            RadioListTile<String>(
              title: const Text('Confirmer le créneau demandé'),
              subtitle: Text(widget.appointment.requestedDateEmployee != null
                  ? 'Accepter la date/heure proposée par le salarié'
                  : 'Aucune date spécifiée par le salarié'),
              value: 'CONFIRM',
              groupValue: _selectedAction,
              onChanged: widget.appointment.requestedDateEmployee != null
                  ? (value) {
                      setState(() {
                        _selectedAction = value!;
                        if (widget.appointment.requestedDateEmployee != null) {
                          _proposedDate =
                              widget.appointment.requestedDateEmployee;
                          _proposedTime = TimeOfDay.fromDateTime(
                              widget.appointment.requestedDateEmployee!);
                        }
                      });
                    }
                  : null,
              activeColor: const Color(0xFF8B4A6B),
            ),
            RadioListTile<String>(
              title: const Text('Proposer un autre créneau'),
              subtitle: const Text('Suggérer une date/heure alternative'),
              value: 'PROPOSE',
              groupValue: _selectedAction,
              onChanged: (value) {
                setState(() {
                  _selectedAction = value!;
                });
              },
              activeColor: const Color(0xFF8B4A6B),
            ),
          ],
        ),
      );  
  }

  Widget _buildProposalForm() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF8B4A6B).withValues(alpha: 0.1),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                _selectedAction == 'CONFIRM' 
                    ? Icons.check_circle_outline 
                    : Icons.edit_calendar_outlined,
                color: const Color(0xFF8B4A6B),
                size: 28,
              ),
              const SizedBox(width: 12),
              Text(
                _selectedAction == 'CONFIRM'
                    ? 'Confirmation du rendez-vous'
                    : 'Proposition de créneau',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Color(0xFF8B4A6B),
                ),
              ),
            ],
          ),
          const Divider(height: 24),

            // Type de visite
            const Text(
              'Type de visite',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color(0xFF333333),
              ),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _selectedType,
              decoration: const InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(8)),
                ),
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              items: _appointmentTypes.map((type) {
                return DropdownMenuItem(
                  value: type['value'],
                  child: Text(type['label']!),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedType = value!;
                });
              },
            ),
            const SizedBox(height: 16),

            // Mode du rendez-vous
            const Text(
              'Mode du rendez-vous',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color(0xFF333333),
              ),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _visitMode,
              decoration: const InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(8)),
                ),
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              items: const [
                DropdownMenuItem(value: 'IN_PERSON', child: Text('Présentiel')),
                DropdownMenuItem(value: 'REMOTE', child: Text('À distance')),
              ],
              onChanged: (value) {
                setState(() {
                  _visitMode = value ?? 'IN_PERSON';
                });
              },
            ),
            const SizedBox(height: 16),

            // Date proposée
            const Text(
              'Date du rendez-vous',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color(0xFF333333),
              ),
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: _selectDate,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today, color: Color(0xFF666666)),
                    const SizedBox(width: 8),
                    Text(
                      _proposedDate != null
                          ? '${_proposedDate!.day.toString().padLeft(2, '0')}/${_proposedDate!.month.toString().padLeft(2, '0')}/${_proposedDate!.year}'
                          : 'Sélectionner une date',
                      style: TextStyle(
                        color: _proposedDate != null
                            ? const Color(0xFF333333)
                            : Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Heure proposée
            const Text(
              'Heure du rendez-vous',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color(0xFF333333),
              ),
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: _selectTime,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.access_time, color: Color(0xFF666666)),
                    const SizedBox(width: 8),
                    Text(
                      _proposedTime != null
                          ? _proposedTime!.format(context)
                          : 'Sélectionner une heure',
                      style: TextStyle(
                        color: _proposedTime != null
                            ? const Color(0xFF333333)
                            : Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Lieu
            const Text(
              'Lieu du rendez-vous',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color(0xFF333333),
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _locationController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(8)),
                ),
                hintText: 'Ex: Infirmerie - Bâtiment A',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Veuillez indiquer le lieu du rendez-vous';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Notes médicales
            const Text(
              'Notes médicales',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color(0xFF333333),
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(8)),
                ),
                hintText:
                    'Instructions particulières, préparation nécessaire...',
              ),
            ),
          ],
        ),
      );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _submitProposal,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF8B4A6B),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: _isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Text(
                _selectedAction == 'CONFIRM'
                    ? 'Confirmer le Rendez-vous'
                    : 'Proposer ce Créneau',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }

  String _getAppointmentTypeLabel(String type) {
    final typeMap = {
      for (var item in _appointmentTypes) item['value']: item['label']
    };
    return typeMap[type] ?? type;
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'DEMANDE':
        return 'En attente de traitement';
      case 'PROPOSE':
        return 'Créneau proposé';
      case 'CONFIRME':
        return 'Confirmé';
      case 'ANNULE':
        return 'Annulé';
      default:
        return status;
    }
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day.toString().padLeft(2, '0')}/${dateTime.month.toString().padLeft(2, '0')}/${dateTime.year} à ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}
