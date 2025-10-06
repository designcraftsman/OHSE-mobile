import 'package:flutter/material.dart';
import 'package:oshapp/shared/services/api_service.dart';
import 'package:oshapp/shared/models/employee.dart';
import 'package:provider/provider.dart';

class CreateEmployeeScreen extends StatefulWidget {
  const CreateEmployeeScreen({super.key});

  @override
  State<CreateEmployeeScreen> createState() => _CreateEmployeeScreenState();
}

class _CreateEmployeeScreenState extends State<CreateEmployeeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _positionController = TextEditingController();

  Employee? _selectedManager1;
  Employee? _selectedManager2;
  List<Employee> _availableEmployees = [];
  final List<String> _selectedRoles = ['ROLE_EMPLOYEE'];
  bool _isLoading = false;

  final List<String> _availableRoles = [
    'ROLE_ADMIN',
    'ROLE_RH',
    'ROLE_NURSE',
    'ROLE_DOCTOR',
    'ROLE_HSE',
    'ROLE_EMPLOYEE'
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAvailableEmployees();
    });
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _positionController.dispose();
    super.dispose();
  }

  Future<void> _loadAvailableEmployees() async {
    try {
      final apiService = Provider.of<ApiService>(context, listen: false);
      final employees = await apiService.getAllEmployees();
      if (mounted) {
        setState(() {
          _availableEmployees = employees;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load employees: $e')),
        );
      }
    }
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        final employeeData = {
          'username': _usernameController.text,
          'email': _emailController.text,
          'password': _passwordController.text,
          'firstName': _firstNameController.text,
          'lastName': _lastNameController.text,
          'position': _positionController.text,
          'manager1Id': _selectedManager1?.id,
          'manager2Id': _selectedManager2?.id,
          'roles': _selectedRoles,
        };
        final apiService = Provider.of<ApiService>(context, listen: false);
        await apiService.createEmployee(employeeData);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Employee created successfully!')),
          );
          Navigator.of(context).pop();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to create employee: $e')),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create New Employee'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Section Compte Utilisateur
              _buildSectionHeader('Informations de Connexion', Icons.account_circle),
              const SizedBox(height: 16),
              _buildEmailField(),
              const SizedBox(height: 16),
              _buildPasswordField(),
              const SizedBox(height: 16),
              _buildRolesSection(),
              
              const SizedBox(height: 32),
              
              // Section Informations Personnelles
              _buildSectionHeader('Informations Personnelles', Icons.person),
              const SizedBox(height: 16),
              _buildFirstNameField(),
              const SizedBox(height: 16),
              _buildLastNameField(),
              const SizedBox(height: 16),
              _buildPositionField(),
              
              const SizedBox(height: 32),
              
              // Section Hiérarchie
              _buildSectionHeader('Hiérarchie', Icons.account_tree),
              const SizedBox(height: 16),
              _buildManagerSelection(),
              
              const SizedBox(height: 32),
              
              // Bouton de création
              _buildCreateButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF8B4A6B)),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF8B4A6B),
          ),
        ),
      ],
    );
  }

  Widget _buildEmailField() {
    return TextFormField(
      controller: _emailController,
      decoration: const InputDecoration(
        labelText: 'Email *',
        hintText: 'prenom.nom@entreprise.com',
        prefixIcon: Icon(Icons.email),
        border: OutlineInputBorder(),
      ),
      keyboardType: TextInputType.emailAddress,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'L\'email est obligatoire';
        }
        if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
          return 'Format d\'email invalide';
        }
        return null;
      },
    );
  }

  Widget _buildPasswordField() {
    return TextFormField(
      controller: _passwordController,
      decoration: const InputDecoration(
        labelText: 'Mot de passe *',
        hintText: 'Mot de passe sécurisé (8+ caractères)',
        prefixIcon: Icon(Icons.lock),
        border: OutlineInputBorder(),
      ),
      obscureText: true,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Le mot de passe est obligatoire';
        }
        if (value.length < 6) {
          return 'Le mot de passe doit contenir au moins 6 caractères';
        }
        return null;
      },
    );
  }

  Widget _buildFirstNameField() {
    return TextFormField(
      controller: _firstNameController,
      decoration: const InputDecoration(
        labelText: 'Prénom *',
        hintText: 'Ex: Jean',
        prefixIcon: Icon(Icons.person),
        border: OutlineInputBorder(),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Le prénom est obligatoire';
        }
        return null;
      },
    );
  }

  Widget _buildLastNameField() {
    return TextFormField(
      controller: _lastNameController,
      decoration: const InputDecoration(
        labelText: 'Nom *',
        hintText: 'Ex: Dupont',
        prefixIcon: Icon(Icons.person_outline),
        border: OutlineInputBorder(),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Le nom est obligatoire';
        }
        return null;
      },
    );
  }

  Widget _buildPositionField() {
    return TextFormField(
      controller: _positionController,
      decoration: const InputDecoration(
        labelText: 'Poste *',
        hintText: 'Ex: Développeur, Comptable...',
        prefixIcon: Icon(Icons.work),
        border: OutlineInputBorder(),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Le poste est obligatoire';
        }
        return null;
      },
    );
  }

  Widget _buildRolesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Rôles *',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: _availableRoles.map((role) {
            final isSelected = _selectedRoles.contains(role);
            return FilterChip(
              label: Text(role.replaceAll('ROLE_', '')),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    _selectedRoles.add(role);
                  } else {
                    _selectedRoles.remove(role);
                  }
                });
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildManagerSelection() {
    return Column(
      children: [
        // Manager N+1
        DropdownButtonFormField<Employee>(
          decoration: const InputDecoration(
            labelText: 'Manager N+1 (Supérieur direct)',
            prefixIcon: Icon(Icons.supervisor_account),
            border: OutlineInputBorder(),
          ),
          value: _selectedManager1,
          items: _availableEmployees.map((employee) {
            return DropdownMenuItem<Employee>(
              value: employee,
              child: Text('${employee.firstName} ${employee.lastName}'),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedManager1 = value;
            });
          },
        ),
        const SizedBox(height: 16),
        
        // Manager N+2
        DropdownButtonFormField<Employee>(
          decoration: const InputDecoration(
            labelText: 'Manager N+2 (Supérieur hiérarchique)',
            prefixIcon: Icon(Icons.account_tree),
            border: OutlineInputBorder(),
          ),
          value: _selectedManager2,
          items: _availableEmployees.map((employee) {
            return DropdownMenuItem<Employee>(
              value: employee,
              child: Text('${employee.firstName} ${employee.lastName}'),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedManager2 = value;
            });
          },
        ),
      ],
    );
  }

  Widget _buildCreateButton() {
    return ElevatedButton(
      onPressed: _isLoading ? null : _submitForm,
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF8B4A6B),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16),
      ),
      child: _isLoading
          ? const CircularProgressIndicator(color: Colors.white)
          : const Text(
              'Créer l\'Employé',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
    );
  }
}
