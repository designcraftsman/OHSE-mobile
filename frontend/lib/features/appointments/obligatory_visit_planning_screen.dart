import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:oshapp/shared/services/api_service.dart';
import 'package:oshapp/shared/models/employee.dart';
import 'package:oshapp/features/appointments/widgets/employee_selection_widget.dart';

class ObligatoryVisitPlanningScreen extends StatefulWidget {
  const ObligatoryVisitPlanningScreen({super.key});

  @override
  ObligatoryVisitPlanningScreenState createState() => ObligatoryVisitPlanningScreenState();
}

class ObligatoryVisitPlanningScreenState extends State<ObligatoryVisitPlanningScreen> {
  final _formKey = GlobalKey<FormState>();

  List<Employee> _allEmployees = [];
  List<Employee> _selectedEmployees = [];
  bool _isLoading = true;

  DateTime? _visitDate;
  String _visitType = 'ANNUAL'; // Default value

  @override
  void initState() {
    super.initState();
    _fetchEmployees();
  }

  Future<void> _fetchEmployees() async {
    try {
      final apiService = Provider.of<ApiService>(context, listen: false);
      final employees = await apiService.getAllEmployees();
      if (mounted) {
        setState(() {
          _allEmployees = employees;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur de chargement des employés: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Planifier Visite Obligatoire'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            Text(
              'Sélectionner les employés et la date de la visite.',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 24),
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _buildEmployeeSelector(),
            const SizedBox(height: 24),
            _buildVisitTypeSelector(),
            const SizedBox(height: 24),
            _buildDatePicker(),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _submitForm,
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: theme.colorScheme.onPrimary,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('Planifier les visites'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmployeeSelector() {
    return ListTile(
      leading: const Icon(Icons.group_add_outlined),
      title: const Text('Sélectionner des employés'),
      subtitle: Text('${_selectedEmployees.length} employé(s) sélectionné(s)'),
      trailing: const Icon(Icons.chevron_right),
      onTap: _showEmployeeSelectionDialog,
    );
  }

  void _showEmployeeSelectionDialog() {
    // Create a copy of the selected employees list to manage state within the dialog
    List<Employee> tempSelectedEmployees = List.from(_selectedEmployees);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Sélectionner des Employés'),
          content: SizedBox(
            width: double.maxFinite,
            child: EmployeeSelectionWidget(
              allEmployees: _allEmployees,
              selectedEmployees: tempSelectedEmployees, // Use the temporary list
              onSelectionChanged: (selected) {
                // The widget now updates the temporary list
                tempSelectedEmployees = selected;
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () {
                // On confirmation, update the actual state with the temporary list
                setState(() {
                  _selectedEmployees = tempSelectedEmployees;
                });
                Navigator.of(context).pop();
              },
              child: const Text('Confirmer'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildVisitTypeSelector() {
    return DropdownButtonFormField<String>(
      value: _visitType,
      decoration: const InputDecoration(
        labelText: 'Type de visite',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.category_outlined),
      ),
      items: const [
        DropdownMenuItem(value: 'ANNUAL', child: Text('Visite Annuelle')),
        DropdownMenuItem(value: 'PRE_EMPLOYMENT', child: Text('Visite d\'embauche')),
        DropdownMenuItem(value: 'RETURN_TO_WORK', child: Text('Visite de reprise')),
      ],
      onChanged: (value) {
        if (value != null) {
          setState(() {
            _visitType = value;
          });
        }
      },
    );
  }

  Widget _buildDatePicker() {
    return ListTile(
      leading: const Icon(Icons.calendar_today_outlined),
      title: const Text('Date de la visite'),
      subtitle: Text(_visitDate == null ? 'Non sélectionnée' : '${_visitDate!.toLocal()}'.split(' ')[0]),
      onTap: _pickDate,
    );
  }

  Future<void> _pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _visitDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && picked != _visitDate) {
      setState(() {
        _visitDate = picked;
      });
    }
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      if (_selectedEmployees.isEmpty || _visitDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Veuillez sélectionner des employés et une date.')),
        );
        return;
      }

      final apiService = Provider.of<ApiService>(context, listen: false);
      apiService.createObligatoryAppointments(
        _selectedEmployees.map((e) => int.parse(e.id)).toList(),
        _visitDate!,
        _visitType, // Pass the visit type
      ).then((_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Visites planifiées avec succès!')),
          );
          Navigator.of(context).pop();
        }
      }).catchError((error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erreur lors de la planification: $error')),
          );
        }
      });
    }
  }
}
