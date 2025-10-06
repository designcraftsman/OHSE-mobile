import 'package:flutter/material.dart';
import 'package:oshapp/features/hr/employee_list_screen.dart';
import 'package:oshapp/shared/models/employee.dart';

import 'package:oshapp/shared/services/api_service.dart';
import 'package:provider/provider.dart';

class MandatoryVisitsScreen extends StatefulWidget {
  const MandatoryVisitsScreen({super.key});

  @override
  State<MandatoryVisitsScreen> createState() => _MandatoryVisitsScreenState();
}

class _MandatoryVisitsScreenState extends State<MandatoryVisitsScreen> {
  List<Employee> selectedEmployees = [];
  DateTime? selectedDate;
  TimeOfDay? selectedTime;
  String? selectedType;
  final List<String> visitTypes = ['Embauche', 'Reprise', 'Périodique', 'Surveillance'];
  bool isLoading = false;

  void _pickEmployees() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EmployeeListScreen(
          multiSelect: true,
          onSelected: (emps) {
            setState(() {
              selectedEmployees = emps;
            });
          },
        ),
      ),
    );
  }

  void _submit() async {
    if (selectedEmployees.isEmpty || selectedDate == null || selectedTime == null || selectedType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez remplir tous les champs.')),
      );
      return;
    }
    setState(() => isLoading = true);

    final DateTime dateTime = DateTime(
      selectedDate!.year,
      selectedDate!.month,
      selectedDate!.day,
      selectedTime!.hour,
      selectedTime!.minute,
    );

    try {
      final employeeIds = selectedEmployees.map((e) => int.parse(e.id)).toList();
      final apiService = Provider.of<ApiService>(context, listen: false);
      await apiService.createObligatoryAppointments(
        employeeIds,
        dateTime,
        selectedType!,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Visites obligatoires créées avec succès !')),
      );
      setState(() {
        selectedEmployees = [];
        selectedDate = null;
        selectedTime = null;
        selectedType = null;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de la création: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Créer visites obligatoires'),
        backgroundColor: const Color(0xFFD32F2F),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Sélectionner les salariés :', style: TextStyle(fontWeight: FontWeight.bold)),
                  ElevatedButton.icon(
                    onPressed: _pickEmployees,
                    icon: const Icon(Icons.people),
                    label: Text(selectedEmployees.isEmpty
                        ? 'Choisir des salariés'
                        : '${selectedEmployees.length} sélectionné(s)'),
                  ),
                  if (selectedEmployees.isNotEmpty)
                    Wrap(
                      spacing: 8,
                      children: selectedEmployees.map((e) => Chip(label: Text(e.fullName))).toList(),
                    ),
                  const SizedBox(height: 16),
                  ListTile(
                    title: Text(selectedDate == null
                        ? 'Choisir une date'
                        : 'Date : ${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}'),
                    trailing: const Icon(Icons.calendar_today),
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (date != null) setState(() => selectedDate = date);
                    },
                  ),
                  ListTile(
                    title: Text(selectedTime == null
                        ? 'Choisir une heure'
                        : 'Heure : ${selectedTime!.format(context)}'),
                    trailing: const Icon(Icons.access_time),
                    onTap: () async {
                      final time = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay.now(),
                      );
                      if (time != null) setState(() => selectedTime = time);
                    },
                  ),
                  DropdownButtonFormField<String>(
                    value: selectedType,
                    hint: const Text('Type de visite'),
                    items: visitTypes.map((type) => DropdownMenuItem(
                      value: type,
                      child: Text(type),
                    )).toList(),
                    onChanged: (v) => setState(() => selectedType = v),
                  ),
                  const SizedBox(height: 24),
                  Center(
                    child: ElevatedButton.icon(
                      onPressed: isLoading ? null : _submit,
                      icon: const Icon(Icons.check),
                      label: const Text('Créer visites'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD32F2F),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
} 