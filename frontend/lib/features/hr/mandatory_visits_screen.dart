import 'package:flutter/material.dart';

import 'package:oshapp/shared/services/api_service.dart';
import 'package:oshapp/shared/models/appointment_request.dart';
import 'package:oshapp/shared/models/user.dart';
import 'package:oshapp/shared/widgets/app_logo.dart';
import 'package:provider/provider.dart';

class MandatoryVisitsScreen extends StatefulWidget {
  const MandatoryVisitsScreen({super.key});

  @override
  State<MandatoryVisitsScreen> createState() => _MandatoryVisitsScreenState();
}

class _MandatoryVisitsScreenState extends State<MandatoryVisitsScreen> {

  late ApiService _apiService;
  final _formKey = GlobalKey<FormState>();
  
  List<User> _employees = [];
  List<User> _selectedEmployees = [];
  String _selectedVisitType = 'EMBAUCHE';
  DateTime? _scheduledDate;
  TimeOfDay? _scheduledTime;
  String _location = 'Infirmerie - Bâtiment A';
  String _visitMode = 'IN_PERSON';
  final _notesController = TextEditingController();
  bool _isLoading = false;
  bool _isLoadingEmployees = true;
  
  final List<Map<String, String>> _mandatoryVisitTypes = [
    {'value': 'EMBAUCHE', 'label': 'Visite d\'embauche'},
    {'value': 'REPRISE', 'label': 'Visite de reprise'},
    {'value': 'PERIODIQUE', 'label': 'Visite périodique'},
    {'value': 'SURVEILLANCE_PARTICULIERE', 'label': 'Surveillance particulière'},
    {'value': 'POSTE', 'label': 'Visite de poste'},
  ];

  @override
  void initState() {
    super.initState();
    _apiService = Provider.of<ApiService>(context, listen: false);
    _loadEmployees();
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadEmployees() async {
    setState(() {
      _isLoadingEmployees = true;
    });

    try {
      final employees = await _apiService.getAllUsers();
      setState(() {
        _employees = employees.where((user) => user.hasRole('EMPLOYEE')).toList();
        _isLoadingEmployees = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingEmployees = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors du chargement des employés: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _scheduledDate ?? DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _scheduledDate = picked;
      });
    }
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _scheduledTime ?? const TimeOfDay(hour: 9, minute: 0),
    );
    if (picked != null) {
      setState(() {
        _scheduledTime = picked;
      });
    }
  }

  Future<void> _scheduleMandatoryVisits() async {
    if (!_formKey.currentState!.validate()) return;
    
    if (_selectedEmployees.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner au moins un employé'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    
    if (_scheduledDate == null || _scheduledTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner une date et une heure'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final scheduledDateTime = DateTime(
        _scheduledDate!.year,
        _scheduledDate!.month,
        _scheduledDate!.day,
        _scheduledTime!.hour,
        _scheduledTime!.minute,
      );

      final request = AppointmentRequest(
        motif: 'Visite Médicale Obligatoire',
        notes: _notesController.text,
        requestedDateEmployee: scheduledDateTime.toIso8601String(),
        visitMode: _visitMode,
        employeeId: int.parse(_selectedEmployees.first.id),
      );

      await _apiService.createAppointment(request);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${_selectedEmployees.length} visite(s) obligatoire(s) programmée(s) avec succès !'),
            backgroundColor: Colors.green,
          ),
        );
        
        // Réinitialiser le formulaire
        setState(() {
          _selectedEmployees.clear();
          _scheduledDate = null;
          _scheduledTime = null;
          _notesController.clear();
        });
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
      appBar: AppBar(
        title: const Text('Visites Obligatoires'),
        backgroundColor: const Color(0xFF8B4A6B),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadEmployees,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWorkflowHeader(),
              const SizedBox(height: 24),
              _buildVisitTypeSelection(),
              const SizedBox(height: 24),
              _buildEmployeeSelection(),
              const SizedBox(height: 24),
              _buildSchedulingForm(),
              const SizedBox(height: 32),
              _buildSubmitButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWorkflowHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF8B4A6B).withValues(alpha: 0.1),
            const Color(0xFFB8956A).withValues(alpha: 0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const AppLogo(size: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Workflow OSHapp - Cas particulier RH',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF8B4A6B),
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      'Programmation de visites médicales obligatoires',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.info, color: Colors.blue, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Les visites obligatoires sont initiées par les RH selon la réglementation. Notifications automatiques envoyées à tous les acteurs concernés.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.blue[700],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVisitTypeSelection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.medical_services, color: Color(0xFF8B4A6B)),
                SizedBox(width: 8),
                Text(
                  'Type de visite obligatoire',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Color(0xFF8B4A6B),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedVisitType,
              decoration: const InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(8)),
                ),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              items: _mandatoryVisitTypes.map((type) {
                return DropdownMenuItem(
                  value: type['value'],
                  child: Text(type['label']!),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedVisitType = value!;
                });
              },
            ),
            const SizedBox(height: 12),
            _buildVisitTypeDescription(),
          ],
        ),
      ),
    );
  }

  Widget _buildVisitTypeDescription() {
    String description;
    switch (_selectedVisitType) {
      case 'EMBAUCHE':
        description = 'Visite médicale obligatoire pour tous les nouveaux employés avant la prise de poste.';
        break;
      case 'REPRISE':
        description = 'Visite de reprise après un arrêt de travail de plus de 30 jours ou pour maladie professionnelle.';
        break;
      case 'PERIODIQUE':
        description = 'Visite médicale périodique selon la réglementation (tous les 2 à 5 ans selon le poste).';
        break;
      case 'SURVEILLANCE_PARTICULIERE':
        description = 'Surveillance médicale renforcée pour les postes à risques particuliers.';
        break;
      case 'POSTE':
        description = 'Visite liée à un changement de poste ou à l\'exposition à de nouveaux risques.';
        break;
      default:
        description = 'Sélectionnez un type de visite pour voir sa description.';
    }
    
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        description,
        style: TextStyle(
          fontSize: 12,
          color: Colors.grey[700],
        ),
      ),
    );
  }

  Widget _buildEmployeeSelection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.people, color: Color(0xFF8B4A6B)),
                const SizedBox(width: 8),
                const Text(
                  'Sélection des employés',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Color(0xFF8B4A6B),
                  ),
                ),
                const Spacer(),
                if (_selectedEmployees.isNotEmpty)
                  Chip(
                    label: Text('${_selectedEmployees.length} sélectionné(s)'),
                    backgroundColor: const Color(0xFF8B4A6B).withValues(alpha: 0.1),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            if (_isLoadingEmployees)
              const Center(child: CircularProgressIndicator())
            else if (_employees.isEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                child: const Text(
                  'Aucun employé trouvé',
                  style: TextStyle(color: Colors.grey),
                ),
              )
            else
              Column(
                children: [
                  Row(
                    children: [
                      ElevatedButton.icon(
                        onPressed: () {
                          setState(() {
                            _selectedEmployees = List.from(_employees);
                          });
                        },
                        icon: const Icon(Icons.select_all, size: 16),
                        label: const Text('Tout sélectionner'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF8B4A6B).withValues(alpha: 0.1),
                          foregroundColor: const Color(0xFF8B4A6B),
                        ),
                      ),
                      const SizedBox(width: 8),
                      TextButton.icon(
                        onPressed: () {
                          setState(() {
                            _selectedEmployees.clear();
                          });
                        },
                        icon: const Icon(Icons.clear, size: 16),
                        label: const Text('Tout désélectionner'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    height: 200,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ListView.builder(
                      itemCount: _employees.length,
                      itemBuilder: (context, index) {
                        final employee = _employees[index];
                        final isSelected = _selectedEmployees.contains(employee);
                        
                        return CheckboxListTile(
                          title: Text(employee.email),
                          subtitle: Text('ID: ${employee.id}'),
                          value: isSelected,
                          onChanged: (bool? value) {
                            setState(() {
                              if (value == true) {
                                _selectedEmployees.add(employee);
                              } else {
                                _selectedEmployees.remove(employee);
                              }
                            });
                          },
                          activeColor: const Color(0xFF8B4A6B),
                          dense: true,
                        );
                      },
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSchedulingForm() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.schedule, color: Color(0xFF8B4A6B)),
                SizedBox(width: 8),
                Text(
                  'Programmation des visites',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Color(0xFF8B4A6B),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Date programmée
            const Text(
              'Date de la visite',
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
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today, color: Color(0xFF666666)),
                    const SizedBox(width: 8),
                    Text(
                      _scheduledDate != null
                          ? '${_scheduledDate!.day.toString().padLeft(2, '0')}/${_scheduledDate!.month.toString().padLeft(2, '0')}/${_scheduledDate!.year}'
                          : 'Sélectionner une date',
                      style: TextStyle(
                        color: _scheduledDate != null ? const Color(0xFF333333) : Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Heure programmée
            const Text(
              'Heure de la visite',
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
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.access_time, color: Color(0xFF666666)),
                    const SizedBox(width: 8),
                    Text(
                      _scheduledTime != null
                          ? _scheduledTime!.format(context)
                          : 'Sélectionner une heure',
                      style: TextStyle(
                        color: _scheduledTime != null ? const Color(0xFF333333) : Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Lieu
            const Text(
              'Lieu de la visite',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color(0xFF333333),
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              initialValue: _location,
              decoration: const InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(8)),
                ),
                hintText: 'Ex: Infirmerie - Bâtiment A',
              ),
              onChanged: (value) {
                _location = value;
              },
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Veuillez indiquer le lieu de la visite';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Visit Mode
            const Text(
              'Mode de la visite',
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
            const SizedBox(height: 16),

            // Notes
            const Text(
              'Notes et instructions',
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
                hintText: 'Instructions particulières, documents à apporter...',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _scheduleMandatoryVisits,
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
            : const Text(
                'Programmer les Visites Obligatoires',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }
}
