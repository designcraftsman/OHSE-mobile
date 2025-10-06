import 'package:flutter/material.dart';
import 'package:oshapp/shared/models/employee.dart';
import 'package:oshapp/shared/models/user.dart';
import 'package:oshapp/shared/services/api_service.dart';
import 'package:oshapp/features/doctor/medical_record_screen.dart';
import 'package:oshapp/features/hr/create_user_screen.dart';
import 'package:provider/provider.dart';

class EmployeeListScreen extends StatefulWidget {
  final bool multiSelect;
  final Function(List<Employee>)? onSelected;
  const EmployeeListScreen({super.key, this.multiSelect = false, this.onSelected});

  @override
  State<EmployeeListScreen> createState() => _EmployeeListScreenState();
}

class _EmployeeListScreenState extends State<EmployeeListScreen> {
  List<Employee> _employees = [];
  bool _isLoading = true;
  final List<Employee> _selected = [];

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
          _employees = employees;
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

  void _showDetails(Employee emp) {
    var user=Provider.of<User>(context, listen: false);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(emp.fullName),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Email : ${user.email}'),
            if (emp.jobTitle != null) Text('emploie : ${emp.jobTitle}'),
            if (emp.department != null) Text('Département : ${emp.department}'),
            if (emp.phoneNumber != null) Text('Téléphone : ${emp.phoneNumber}'),
            if (emp.hireDate != null) Text('Date embauche : ${emp.hireDate!.day}/${emp.hireDate!.month}/${emp.hireDate!.year}'),
            if (emp.address != null) Text('Adresse : ${emp.address}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Liste des salariés'),
        backgroundColor: Theme.of(context).primaryColor,
        actions: [
          if (widget.multiSelect && widget.onSelected != null)
            IconButton(
              icon: const Icon(Icons.check),
              onPressed: () {
                widget.onSelected!(_selected);
                Navigator.of(context).pop();
              },
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CreateUserScreen()),
          );
        },
        tooltip: 'Créer un utilisateur',
        child: const Icon(Icons.add),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadEmployees,
              child: _employees.isEmpty
                  ? const Center(child: Text('Aucun salarié trouvé.'))
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: _employees.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final emp = _employees[index];
                        final selected = _selected.contains(emp);
                        return Card(
                          child: ListTile(
                            leading: CircleAvatar(child: Text(emp.initials)),
                            title: Text(emp.fullName),
                            subtitle: Text(emp.jobTitle ?? ''),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.folder_shared),
                                  tooltip: 'Dossier médical',
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            MedicalRecordScreen(employee: emp),
                                      ),
                                    );
                                  },
                                ),
                                widget.multiSelect
                                    ? Checkbox(
                                        value: selected,
                                        onChanged: (v) {
                                          setState(() {
                                            if (v == true) {
                                              _selected.add(emp);
                                            } else {
                                              _selected.remove(emp);
                                            }
                                          });
                                        },
                                      )
                                    : IconButton(
                                        icon: const Icon(Icons.info_outline),
                                        onPressed: () => _showDetails(emp),
                                      ),
                              ],
                            ),
                            onTap: widget.multiSelect
                                ? () {
                                    setState(() {
                                      if (selected) {
                                        _selected.remove(emp);
                                      } else {
                                        _selected.add(emp);
                                      }
                                    });
                                  }
                                : () => _showDetails(emp),
                          ),
                        );
                      }, // end of itemBuilder
                    ), // end of ListView.separated
            ), // end of RefreshIndicator
    );
  }
} 