import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:oshapp/shared/models/user.dart';
import 'package:oshapp/shared/services/api_service.dart';

class EditUserScreen extends StatefulWidget {
  final User user;

  const EditUserScreen({super.key, required this.user});

  @override
  EditUserScreenState createState() => EditUserScreenState();
}

class EditUserScreenState extends State<EditUserScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _emailController;
  late Set<String> _selectedRoles;
  late bool _isActive;
  bool _isLoading = false;

  final List<String> _availableRoles = [
    'ROLE_ADMIN',
    'ROLE_RH',
    'ROLE_NURSE',
    'ROLE_DOCTOR',
    'ROLE_HSE',
    'ROLE_EMPLOYEE'
  ];

  String _mapRoleOutbound(String role) {
    final r = role.trim().toUpperCase();
    if (r == 'ROLE_INFIRMIER' || r == 'INFIRMIER') return 'ROLE_NURSE';
    if (r == 'ROLE_MEDECIN' || r == 'MEDECIN') return 'ROLE_DOCTOR';
    if (r == 'ROLE_MANAGER' || r == 'MANAGER') return '';
    // Keep valid roles as-is
    return r.startsWith('ROLE_') ? r : 'ROLE_$r';
  }

  List<String> _sanitizeRoles(Iterable<String> roles) {
    final mapped = roles.map(_mapRoleOutbound).where((r) => r.isNotEmpty);
    final allowed = {
      'ROLE_ADMIN',
      'ROLE_RH',
      'ROLE_NURSE',
      'ROLE_DOCTOR',
      'ROLE_HSE',
      'ROLE_EMPLOYEE',
    };
    return mapped.where(allowed.contains).toSet().toList();
  }

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.user.email);
    // Sanitize incoming roles so the chips reflect valid backend roles
    _selectedRoles = _sanitizeRoles(widget.user.roles).toSet();
    _isActive = widget.user.isActive;
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _updateUser() async {
    if (!_formKey.currentState!.validate()) return;

    final originalIsActive = _isActive;
    setState(() => _isLoading = true);

    final apiService = Provider.of<ApiService>(context, listen: false);

    try {
      final sanitized = _sanitizeRoles(_selectedRoles);
      await apiService.updateUser(int.parse(widget.user.id),
          email: _emailController.text, roles: sanitized, isActive: _isActive);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Utilisateur mis à jour avec succès!'),
              backgroundColor: Colors.green),
        );
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.red),
        );
        // Revert to original state on failure
        setState(() {
          _isActive = originalIsActive;
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Modifier l\'utilisateur'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                    labelText: 'Email', hintText: 'exemple@domaine.com'),
                validator: (value) {
                  if (value == null || !value.contains('@'))
                    return 'Email invalide.';
                  return null;
                },
              ),
              const SizedBox(height: 24),
              const Text('Rôles',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              Wrap(
                spacing: 8.0,
                children: _availableRoles.map((role) {
                  return FilterChip(
                    label: Text(role.replaceFirst('ROLE_', '')),
                    selected: _selectedRoles.contains(role),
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
              const SizedBox(height: 24),
              SwitchListTile(
                title: const Text('Actif'),
                value: _isActive,
                onChanged: (bool value) {
                  setState(() {
                    _isActive = value;
                  });
                },
                subtitle: Text(_isActive
                    ? 'L\'utilisateur est actif'
                    : 'L\'utilisateur est inactif'),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _isLoading ? null : _updateUser,
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Mettre à jour'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
