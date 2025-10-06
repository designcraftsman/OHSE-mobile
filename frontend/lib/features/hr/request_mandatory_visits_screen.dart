import 'package:flutter/material.dart';
import 'package:oshapp/features/appointments/widgets/employee_selection_widget.dart';
import 'package:oshapp/shared/models/employee.dart';
import 'package:oshapp/shared/services/api_service.dart';
import 'package:provider/provider.dart';

class RequestMandatoryVisitsScreen extends StatefulWidget {
  final String title;
  final String visitType;

  const RequestMandatoryVisitsScreen({
    super.key,
    required this.title,
    required this.visitType,
  });

  @override
  RequestMandatoryVisitsScreenState createState() => RequestMandatoryVisitsScreenState();
}

class RequestMandatoryVisitsScreenState
    extends State<RequestMandatoryVisitsScreen> {
  List<Employee> _allEmployees = [];
  List<Employee> _selectedEmployees = [];
  bool _isLoading = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadEmployees();
  }

  Future<void> _loadEmployees() async {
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load employees: $e')),
        );
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _submitRequest() async {
    if (_selectedEmployees.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez sélectionner au moins un employé.')),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final apiService = Provider.of<ApiService>(context, listen: false);
      final employeeIds = _selectedEmployees.map((e) => int.parse(e.id)).toList();
      await apiService.requestMandatoryVisits(employeeIds, widget.visitType);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Demande de visites de reprise envoyée avec succès.')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors de l_envoi de la demande: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _allEmployees.isEmpty
              ? const Center(child: Text('Aucun employé trouvé.'))
              :

          Column(
            children: [
              Expanded(
                child: EmployeeSelectionWidget(
                  allEmployees: _allEmployees,
                  selectedEmployees: _selectedEmployees,
                  onSelectionChanged: (selected) {
                    setState(() {
                      _selectedEmployees = selected;
                    });
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _selectedEmployees.isNotEmpty && !_isSubmitting
                        ? _submitRequest
                        : null,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: theme.colorScheme.onPrimary,
                    ),
                    child: _isSubmitting
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Soumettre la Demande'),
                  ),
                ),
              ),
            ],
          ),
    );
  }
}
