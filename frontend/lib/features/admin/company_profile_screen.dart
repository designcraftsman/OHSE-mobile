import 'package:flutter/material.dart';
import 'package:oshapp/shared/models/company.dart';
import 'package:oshapp/shared/services/api_service.dart';
import 'package:oshapp/shared/errors/api_exception.dart';
import 'package:oshapp/shared/services/auth_service.dart';
import 'package:provider/provider.dart';
import 'edit_company_profile_screen.dart';

class CompanyProfileScreen extends StatefulWidget {
  const CompanyProfileScreen({super.key});

  @override
  State<CompanyProfileScreen> createState() => _CompanyProfileScreenState();
}

class _CompanyProfileScreenState extends State<CompanyProfileScreen> {
  late final ApiService _apiService;
  Company? _company;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _apiService = Provider.of<ApiService>(context, listen: false);
    _fetchCompanyProfile();
  }

  Future<void> _fetchCompanyProfile() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final company = await _apiService.getCompanyProfile();
      if (mounted) {
        setState(() {
          _company = company;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        if (e is ApiException && e.statusCode == 404) {
          // No company profile yet: show empty state instead of an error
          setState(() {
            _company = null;
            _error = null;
            _isLoading = false;
          });
        } else {
          setState(() {
            _error = 'Erreur de chargement du profil: ${e.toString()}';
            _isLoading = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil de l\'entreprise'),
      ),
      body: RefreshIndicator(
        onRefresh: _fetchCompanyProfile,
        child: _buildBody(),
      ),
      floatingActionButton: _buildEditButton(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: _fetchCompanyProfile, child: const Text('Réessayer')),
            ],
          ),
        ),
      );
    }

    if (_company == null) {
      return const Center(child: Text('Aucune donnée d\'entreprise trouvée.'));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _buildProfileCard(_company!),
          const SizedBox(height: 20),
          _buildContactInfo(_company!),
          const SizedBox(height: 20),
          _buildCompanyDetails(_company!),
        ],
      ),
    );
  }

  Widget _buildProfileCard(Company company) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 40,
              child: Icon(Icons.business, size: 40),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(company.name, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 5),
                  Text(company.sector, style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactInfo(Company company) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        leading: Icon(Icons.location_on, color: Theme.of(context).primaryColor),
        title: const Text('Adresse'),
        subtitle: Text(company.address),
      ),
    );
  }

  Widget _buildCompanyDetails(Company company) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Column(
        children: [
          ListTile(
            leading: Icon(Icons.phone, color: Theme.of(context).primaryColor),
            title: const Text('Téléphone'),
            subtitle: Text(company.phone),
          ),
          const Divider(),
          ListTile(
            leading: Icon(Icons.email, color: Theme.of(context).primaryColor),
            title: const Text('Email'),
            subtitle: Text(company.email),
          ),
          const Divider(),
          ListTile(
            leading: Icon(Icons.web, color: Theme.of(context).primaryColor),
            title: const Text('Site Web'),
            subtitle: Text(company.website ?? 'Non disponible'),
          ),
          const Divider(),
          ListTile(
            leading: Icon(Icons.people, color: Theme.of(context).primaryColor),
            title: const Text('Effectif'),
            subtitle: Text(company.headcount.toString()),
          ),
          const Divider(),
          ListTile(
            leading: Icon(Icons.badge, color: Theme.of(context).primaryColor),
            title: const Text('SIRET'),
            subtitle: Text(company.siret),
          ),
        ],
      ),
    );
  }

  Widget? _buildEditButton() {
    final authService = Provider.of<AuthService>(context, listen: false);
    if (authService.roles.contains('ADMIN') && _company != null) {
      return FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => EditCompanyProfileScreen(company: _company!),
            ),
          );
          if (result == true) {
            _fetchCompanyProfile(); // Refresh data if changes were made
          }
        },
        tooltip: 'Modifier le profil',
        child: const Icon(Icons.edit),
      );
    }
    return null;
  }
}
