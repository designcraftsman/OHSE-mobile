import 'package:flutter/material.dart';

import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:oshapp/shared/services/api_service.dart';
import 'package:oshapp/shared/services/auth_service.dart';
import 'package:oshapp/shared/models/employee.dart';
import 'package:oshapp/shared/models/employee_creation_request_dto.dart';

class ProfileCompletionScreen extends StatefulWidget {
  static const routeName = '/profile_completion';

  const ProfileCompletionScreen({super.key, required this.employeeId});

  final int employeeId;

  @override
  ProfileCompletionScreenState createState() => ProfileCompletionScreenState();
}

class ProfileCompletionScreenState extends State<ProfileCompletionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _positionController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _zipCodeController = TextEditingController();
  final _countryController = TextEditingController();
  final _cinController = TextEditingController();
  final _departmentController = TextEditingController();
  final _startDateController = TextEditingController();
  final _emailController = TextEditingController();

  bool _isLoading = true; // Start with loading true
  Employee? _employee;
  String? _email;


  @override
  void initState() {
    super.initState();
    // Arguments are fetched in didChangeDependencies
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Get user info from AuthService
    final authService = Provider.of<AuthService>(context, listen: false);
    _email = authService.email; // Get email directly from AuthService
    _emailController.text = _email ?? '';

    // Load the rest of the profile
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final apiService = Provider.of<ApiService>(context, listen: false);
      
      // Get employee profile, which includes the email
      final employee = await apiService.getCurrentEmployeeProfile();
      
      if (mounted) {
        setState(() {
          _employee = employee;
        // Email is already set from AuthService in didChangeDependencies

          // Pre-fill fields if there's existing data
          _firstNameController.text = employee.firstName ?? '';
          _lastNameController.text = employee.lastName ?? '';
          _positionController.text = employee.jobTitle ?? '';
          _phoneController.text = employee.phoneNumber ?? '';
          _addressController.text = employee.address ?? '';
          _cinController.text = employee.cin ?? '';
          _cityController.text = employee.city ?? '';
          _zipCodeController.text = employee.zipCode ?? '';
          _countryController.text = employee.country ?? '';
          _departmentController.text = employee.department ?? '';
          
          // Format date properly for display
          if (employee.hireDate != null) {
            _startDateController.text = DateFormat('yyyy-MM-dd').format(employee.hireDate!);
          }
          
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur chargement du profil: $e')),
        );
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _positionController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _zipCodeController.dispose();
    _countryController.dispose();
    _departmentController.dispose();
    _startDateController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  String _getDashboardRoute(List<String> roles) {
    // roles here are normalized by AuthService (e.g., ['ADMIN', 'HR'])
    if (roles.contains('ADMIN')) return '/admin_home';
    if (roles.contains('HSE')) return '/hse_home';
    if (roles.contains('DOCTOR')) return '/doctor_home';
    if (roles.contains('NURSE')) return '/nurse_home';
    if (roles.contains('HR')) return '/rh_home';
    return '/employee_home'; // Default route
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _employee?.hireDate ?? DateTime.now(),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      locale: const Locale('fr', 'FR'),
    );
    if (picked != null) {
      setState(() {
        _startDateController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Future<void> _submitProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      final user = authService.user;

      if (user == null || _employee == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Erreur: Données utilisateur incomplètes.')),
          );
          setState(() => _isLoading = false);
        }
        return;
      }

      // Convert role names (String) to role IDs (int)
      // For now, we'll use a simple mapping based on standard roles
      final roleIds = user.roles.map((roleName) {
        switch (roleName) {
          case 'EMPLOYEE':
            return 1;
          case 'HR':
            return 2;
          case 'NURSE':
            return 3;
          case 'DOCTOR':
            return 4;
          case 'HSE':
            return 5;
          case 'ADMIN':
            return 6;
          default:
            return 1; // Default to employee role
        }
      }).toList();

      final profileData = EmployeeCreationRequestDTO(
        id: _employee!.id,
        userId: user.id,
        firstName: _firstNameController.text,
        lastName: _lastNameController.text,
        email: _emailController.text,
        phoneNumber: _phoneController.text,
        address: _addressController.text,
        jobTitle: _positionController.text,
        department: _departmentController.text,
        roleIds: roleIds,
        managerId: _employee!.manager?.id,
      );

      // L'API met à jour le profil ET le backend doit retourner le nouvel état de l'employé
      final apiService = Provider.of<ApiService>(context, listen: false);
      await apiService.updateEmployeeProfile(profileData);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profil mis à jour avec succès!')),
        );

        // Mark profile as completed in AuthService and navigate
        final authService = Provider.of<AuthService>(context, listen: false);
        await authService.markProfileAsCompleted();

        if (mounted) {
          final route = _getDashboardRoute(authService.roles);
          // Use pushNamedAndRemoveUntil to clear the navigation stack and prevent going back.
          Navigator.of(context).pushNamedAndRemoveUntil(route, (Route<dynamic> route) => false);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors de la mise à jour: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Widget _buildSectionCard({required String title, required List<Widget> children}) {
    return Card(
      elevation: 2.0,
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Theme.of(context).primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16.0),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? hintText,
    bool enabled = true,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      enabled: enabled,
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        prefixIcon: Icon(icon, color: Theme.of(context).primaryColor),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.0),
        ),
        filled: true,
        fillColor: enabled ? Colors.white : Colors.grey[200],
      ),
      validator: validator ??
          (value) {
            if (value == null || value.isEmpty) {
              return 'Veuillez entrer $label';
            }
            return null;
          },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Finaliser Votre Profil'),
        centerTitle: true,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                children: [
                  _buildSectionCard(
                    title: 'Informations Personnelles',
                    children: [
                      _buildTextField(
                        controller: _emailController,
                        label: 'Email',
                        icon: Icons.email_outlined,
                        enabled: false, // Champ non modifiable
                        hintText: 'Votre adresse email',
                        validator: null, // Aucune validation requise
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        controller: _firstNameController,
                        label: 'Prénom',
                        icon: Icons.person_outline,
                        hintText: 'Ex: Jean',
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        controller: _lastNameController,
                        label: 'Nom',
                        icon: Icons.person_outline,
                        hintText: 'Ex: Dupont',
                      ),
                    ],
                  ),
                  _buildSectionCard(
                    title: 'Contact',
                    children: [
                      _buildTextField(
                        controller: _phoneController,
                        label: 'Téléphone',
                        icon: Icons.phone_outlined,
                        hintText: 'Ex: 06 12 34 56 78',
                      ),
                    ],
                  ),
                  _buildSectionCard(
                    title: 'Adresse',
                    children: [
                      _buildTextField(
                        controller: _addressController,
                        label: 'Adresse',
                        icon: Icons.location_on_outlined,
                        hintText: 'Ex: 123 Rue de la République',
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              controller: _cityController,
                              label: 'Ville',
                              icon: Icons.location_city,
                              hintText: 'Ex: Paris',
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildTextField(
                              controller: _zipCodeController,
                              label: 'Code Postal',
                              icon: Icons.local_post_office_outlined,
                              hintText: 'Ex: 75001',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        controller: _countryController,
                        label: 'Pays',
                        icon: Icons.public_outlined,
                        hintText: 'Ex: France',
                      ),
                    ],
                  ),
                  _buildSectionCard(
                    title: 'Informations Professionnelles',
                    children: [
                      _buildTextField(
                        controller: _positionController,
                        label: 'Poste',
                        icon: Icons.work_outline,
                        hintText: 'Ex: Développeur Full-Stack',
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        controller: _departmentController,
                        label: 'Département',
                        icon: Icons.business_outlined,
                        hintText: 'Ex: Ingénierie',
                      ),
                      const SizedBox(height: 16),
                      InkWell(
                        onTap: () => _selectDate(context),
                        child: AbsorbPointer(
                          child: _buildTextField(
                            controller: _startDateController,
                            label: 'Date de début',
                            icon: Icons.calendar_today_outlined,
                            hintText: 'Sélectionnez une date',
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Veuillez sélectionner une date';
                              }
                              return null;
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 50,
                          child: ElevatedButton.icon(
                            onPressed: _submitProfile,
                            icon: const Icon(Icons.save_alt_outlined),
                            label: const Text(
                              'Enregistrer',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Theme.of(context).primaryColor,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12.0),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: SizedBox(
                          height: 50,
                          child: OutlinedButton(
                            onPressed: () {
                              final authService = Provider.of<AuthService>(context, listen: false);
                              final route = _getDashboardRoute(authService.roles);
                              Navigator.of(context).pushReplacementNamed(route);
                            },
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: Theme.of(context).primaryColor),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12.0),
                              ),
                            ),
                            child: const Text('Retour'),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
    );
  }
}
