import 'package:flutter/material.dart';
import 'package:oshapp/shared/models/employee.dart';
import 'package:oshapp/shared/models/user.dart';
import 'package:provider/provider.dart';

class EmployeeSelectionWidget extends StatefulWidget {
  final List<Employee> allEmployees;
  final List<Employee> selectedEmployees;
  final ValueChanged<List<Employee>> onSelectionChanged;

  const EmployeeSelectionWidget({
    super.key,
    required this.allEmployees,
    required this.selectedEmployees,
    required this.onSelectionChanged,
  });

  @override
  EmployeeSelectionWidgetState createState() => EmployeeSelectionWidgetState();
}

class EmployeeSelectionWidgetState extends State<EmployeeSelectionWidget> {
  late List<Employee> _filteredEmployees;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _filteredEmployees = widget.allEmployees;
    _searchController.addListener(_filterEmployees);
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterEmployees);
    _searchController.dispose();
    super.dispose();
  }

  void _filterEmployees() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredEmployees = widget.allEmployees.where((employee) {
        final fullName = '${employee.firstName} ${employee.lastName}'.toLowerCase();
        return fullName.contains(query);
      }).toList();
    });
  }

  void _onEmployeeSelected(bool? selected, Employee employee) {
    final newSelection = List<Employee>.from(widget.selectedEmployees);
    if (selected == true) {
      if (!newSelection.any((e) => e.id == employee.id)) {
        newSelection.add(employee);
      }
    } else {
      newSelection.removeWhere((e) => e.id == employee.id);
    }
    widget.onSelectionChanged(newSelection);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: TextField(
            controller: _searchController,
            decoration: const InputDecoration(
              labelText: 'Rechercher un employé',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _filteredEmployees.length,
            itemBuilder: (context, index) {
              final employee = _filteredEmployees[index];
              final isSelected = widget.selectedEmployees.any((e) => e.id == employee.id);
              final user = Provider.of<User>(context);
              return CheckboxListTile(
                title: Text('${employee.firstName} ${employee.lastName}'),
                subtitle: Text(user.email),
                value: isSelected,
                onChanged: (bool? selected) {
                  _onEmployeeSelected(selected, employee);
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
