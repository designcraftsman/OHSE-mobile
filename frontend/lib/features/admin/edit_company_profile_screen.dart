import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:oshapp/shared/models/company.dart';
import 'package:oshapp/shared/services/api_service.dart';

class EditCompanyProfileScreen extends StatefulWidget {
  final Company company;

  const EditCompanyProfileScreen({super.key, required this.company});

  @override
  EditCompanyProfileScreenState createState() => EditCompanyProfileScreenState();
}

class EditCompanyProfileScreenState extends State<EditCompanyProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _addressController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  late TextEditingController _sectorController;
  late TextEditingController _siretController;
  late TextEditingController _headcountController;
  late TextEditingController _websiteController;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.company.name);
    _addressController = TextEditingController(text: widget.company.address);
    _phoneController = TextEditingController(text: widget.company.phone);
    _emailController = TextEditingController(text: widget.company.email);
    _sectorController = TextEditingController(text: widget.company.sector);
    _siretController = TextEditingController(text: widget.company.siret);
    _headcountController = TextEditingController(text: widget.company.headcount.toString());
    _websiteController = TextEditingController(text: widget.company.website);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _sectorController.dispose();
    _siretController.dispose();
    _headcountController.dispose();
    _websiteController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    final updatedCompany = Company(
      id: widget.company.id,
      name: _nameController.text,
      address: _addressController.text,
      phone: _phoneController.text,
      email: _emailController.text,
      sector: _sectorController.text,
      siret: _siretController.text,
      headcount: int.tryParse(_headcountController.text) ?? widget.company.headcount,
      website: _websiteController.text,
    );

    try {
      final apiService = Provider.of<ApiService>(context, listen: false);
      await apiService.updateCompanyProfile(updatedCompany);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profil mis à jour avec succès!')),
        );
        Navigator.of(context).pop(true); // Return true to indicate success
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
        );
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
        title: const Text('Modifier le Profil'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _isLoading ? null : _saveProfile,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16.0),
                children: [
                  _buildTextField(_nameController, 'Nom de l\'entreprise'),
                  _buildTextField(_sectorController, 'Secteur d\'activité'),
                  _buildTextField(_siretController, 'SIRET'),
                  _buildTextField(_addressController, 'Adresse'),
                  _buildTextField(_phoneController, 'Téléphone'),
                  _buildTextField(_emailController, 'Email', keyboardType: TextInputType.emailAddress),
                  _buildTextField(_websiteController, 'Site Web'),
                  _buildTextField(_headcountController, 'Effectif', keyboardType: TextInputType.number),
                ],
              ),
            ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, {TextInputType? keyboardType}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
        keyboardType: keyboardType,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Ce champ ne peut pas être vide';
          }
          return null;
        },
      ),
    );
  }
}
