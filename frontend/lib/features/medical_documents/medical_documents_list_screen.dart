import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../shared/models/medical_document.dart';
import '../../shared/services/api_service.dart';
import '../../shared/config/app_theme.dart';

class MedicalDocumentsListScreen extends StatefulWidget {
  const MedicalDocumentsListScreen({super.key});

  @override
  State<MedicalDocumentsListScreen> createState() =>
      _MedicalDocumentsListScreenState();
}

class _MedicalDocumentsListScreenState
    extends State<MedicalDocumentsListScreen> {
  List<MedicalDocument> _allDocuments = [];
  List<MedicalDocument> _filteredDocuments = [];
  bool _isLoading = false;
  String _error = '';

  // Search filters
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _registrationNumberController =
      TextEditingController();
  final TextEditingController _jobTitleController = TextEditingController();
  String _selectedGender = 'ALL';
  String _sortBy = 'recent';

  // Filter expansion
  bool _isFilterExpanded = false;

  @override
  void initState() {
    super.initState();
    _loadDocuments();
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _registrationNumberController.dispose();
    _jobTitleController.dispose();
    super.dispose();
  }

  Future<void> _loadDocuments() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      final apiService = Provider.of<ApiService>(context, listen: false);
      final documents = await apiService.getAllMedicalDocuments();
      setState(() {
        _allDocuments = documents;
        _filteredDocuments = documents;
        _applySorting();
      });
    } catch (e) {
      setState(() {
        _error = 'Erreur lors du chargement des documents: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _searchDocuments() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      final apiService = Provider.of<ApiService>(context, listen: false);

      // Check if any filter is active
      final hasFilters = _firstNameController.text.isNotEmpty ||
          _lastNameController.text.isNotEmpty ||
          _registrationNumberController.text.isNotEmpty ||
          _jobTitleController.text.isNotEmpty ||
          _selectedGender != 'ALL';

      List<MedicalDocument> documents;

      if (hasFilters) {
        documents = await apiService.searchMedicalDocuments(
          firstName: _firstNameController.text.isEmpty
              ? null
              : _firstNameController.text,
          lastName: _lastNameController.text.isEmpty
              ? null
              : _lastNameController.text,
          registrationNumber: _registrationNumberController.text.isEmpty
              ? null
              : _registrationNumberController.text,
          jobTitle: _jobTitleController.text.isEmpty
              ? null
              : _jobTitleController.text,
          gender: _selectedGender == 'ALL' ? null : _selectedGender,
        );
      } else {
        documents = await apiService.getAllMedicalDocuments();
      }

      setState(() {
        _allDocuments = documents;
        _filteredDocuments = documents;
        _applySorting();
      });
    } catch (e) {
      setState(() {
        _error = 'Erreur lors de la recherche: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _resetFilters() {
    _firstNameController.clear();
    _lastNameController.clear();
    _registrationNumberController.clear();
    _jobTitleController.clear();
    setState(() {
      _selectedGender = 'ALL';
      _sortBy = 'recent';
    });
    _loadDocuments();
  }

  void _applySorting() {
    setState(() {
      switch (_sortBy) {
        case 'nameAsc':
          _filteredDocuments.sort((a, b) => a.fullName.compareTo(b.fullName));
          break;
        case 'nameDesc':
          _filteredDocuments.sort((a, b) => b.fullName.compareTo(a.fullName));
          break;
        case 'registrationAsc':
          _filteredDocuments.sort((a, b) => (a.registrationNumber ?? '')
              .compareTo(b.registrationNumber ?? ''));
          break;
        case 'registrationDesc':
          _filteredDocuments.sort((a, b) => (b.registrationNumber ?? '')
              .compareTo(a.registrationNumber ?? ''));
          break;
        case 'recent':
        default:
          // Keep original order (assumed to be recent first from backend)
          break;
      }
    });
  }

  void _onSortChanged(String? newSort) {
    if (newSort != null) {
      setState(() {
        _sortBy = newSort;
      });
      _applySorting();
    }
  }

  Future<void> _deleteDocument(MedicalDocument document) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: Text(
          'Êtes-vous sûr de vouloir supprimer le document médical de ${document.fullName} ? '
          'Cette action est irréversible.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppTheme.errorColor),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final apiService = Provider.of<ApiService>(context, listen: false);
        await apiService.deleteMedicalDocument(document.id);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content:
                  Text('Document de ${document.fullName} supprimé avec succès'),
              backgroundColor: AppTheme.successColor,
            ),
          );
          _searchDocuments(); // Refresh the list
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Erreur lors de la suppression: $e'),
              backgroundColor: AppTheme.errorColor,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text(
          'Documents médicaux',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppTheme.textOnPrimary,
          ),
        ),
        backgroundColor: AppTheme.primaryColor,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _loadDocuments,
            icon: const Icon(Icons.refresh, color: AppTheme.textOnPrimary),
          ),
          IconButton(
            onPressed: () {
              Navigator.pushNamed(context, '/create_medical_document');
            },
            icon: const Icon(Icons.add, color: AppTheme.textOnPrimary),
            tooltip: 'Créer un document médical',
          ),
        ],
      ),
      body: Column(
        children: [
          // Header with gradient and filters
          Container(
            decoration: const BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
            child: Column(
              children: [
                // Stats summary
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade600,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color:
                                    Colors.blue.shade600.withValues(alpha: 0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.description,
                                color: Colors.white,
                                size: 28,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '${_filteredDocuments.length}',
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const Text(
                                'Documents',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.green.shade600,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.green.shade600
                                    .withValues(alpha: 0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.folder,
                                color: Colors.white,
                                size: 28,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '${_allDocuments.length}',
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const Text(
                                'Total',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Filter toggle button
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16.0, vertical: 8.0),
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _isFilterExpanded = !_isFilterExpanded;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.filter_list,
                            color: AppTheme.textOnPrimary,
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Filtres de recherche',
                            style: TextStyle(
                              color: AppTheme.textOnPrimary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const Spacer(),
                          Icon(
                            _isFilterExpanded
                                ? Icons.expand_less
                                : Icons.expand_more,
                            color: AppTheme.textOnPrimary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Expandable filters
                if (_isFilterExpanded) ...[
                  Container(
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // First row: First Name, Last Name
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _firstNameController,
                                decoration: const InputDecoration(
                                  labelText: 'Prénom',
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextField(
                                controller: _lastNameController,
                                decoration: const InputDecoration(
                                  labelText: 'Nom',
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Second row: Registration Number, Job Title
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _registrationNumberController,
                                decoration: const InputDecoration(
                                  labelText: 'Matricule',
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextField(
                                controller: _jobTitleController,
                                decoration: const InputDecoration(
                                  labelText: 'Poste',
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Third row: Gender and Sort
                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                value: _selectedGender,
                                decoration: const InputDecoration(
                                  labelText: 'Genre',
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                                items: const [
                                  DropdownMenuItem(
                                      value: 'ALL', child: Text('Tous')),
                                  DropdownMenuItem(
                                      value: 'Male', child: Text('Homme')),
                                  DropdownMenuItem(
                                      value: 'Female', child: Text('Femme')),
                                  DropdownMenuItem(
                                      value: 'Other', child: Text('Autre')),
                                ],
                                onChanged: (value) {
                                  if (value != null) {
                                    setState(() {
                                      _selectedGender = value;
                                    });
                                  }
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                value: _sortBy,
                                decoration: const InputDecoration(
                                  labelText: 'Trier par',
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                                items: const [
                                  DropdownMenuItem(
                                      value: 'recent',
                                      child: Text('Récents d\'abord')),
                                  DropdownMenuItem(
                                      value: 'nameAsc', child: Text('Nom A→Z')),
                                  DropdownMenuItem(
                                      value: 'nameDesc',
                                      child: Text('Nom Z→A')),
                                  DropdownMenuItem(
                                      value: 'registrationAsc',
                                      child: Text('Matricule ↑')),
                                  DropdownMenuItem(
                                      value: 'registrationDesc',
                                      child: Text('Matricule ↓')),
                                ],
                                onChanged: _onSortChanged,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Action buttons
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _resetFilters,
                                icon: const Icon(Icons.clear),
                                label: const Text('Réinitialiser'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: _searchDocuments,
                                icon: const Icon(Icons.search),
                                label: _isLoading
                                    ? const Text('Recherche...')
                                    : const Text('Rechercher'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.primaryColor,
                                  foregroundColor: AppTheme.textOnPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
              ],
            ),
          ),

          // Content
          Expanded(
            child: _buildContent(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, '/create_medical_document');
        },
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: AppTheme.textOnPrimary,
        child: const Icon(Icons.add),
        tooltip: 'Créer un document médical',
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
            ),
            SizedBox(height: 16),
            Text('Chargement des documents...'),
          ],
        ),
      );
    }

    if (_error.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: AppTheme.errorColor,
            ),
            const SizedBox(height: 16),
            Text(
              _error,
              style: const TextStyle(color: AppTheme.errorColor),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadDocuments,
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    if (_filteredDocuments.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.description_outlined,
              size: 48,
              color: AppTheme.textSecondary,
            ),
            SizedBox(height: 16),
            Text(
              'Aucun document médical trouvé',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: AppTheme.textSecondary,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Essayez de modifier vos critères de recherche',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _filteredDocuments.length,
      itemBuilder: (context, index) {
        final document = _filteredDocuments[index];
        return _buildDocumentCard(document);
      },
    );
  }

  Widget _buildDocumentCard(MedicalDocument document) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row with name and ID
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Center(
                    child: Text(
                      document.firstName.isNotEmpty &&
                              document.lastName.isNotEmpty
                          ? '${document.firstName[0]}${document.lastName[0]}'
                              .toUpperCase()
                          : 'MD',
                      style: const TextStyle(
                        color: AppTheme.textOnPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        document.fullName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      Text(
                        'Dossier #${document.id}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    switch (value) {
                      case 'view':
                        Navigator.pushNamed(
                          context,
                          '/view_medical_document',
                          arguments: {'documentId': document.id},
                        );
                        break;
                      case 'edit':
                        Navigator.pushNamed(
                          context,
                          '/edit_medical_document',
                          arguments: {'document': document},
                        );
                        break;
                      case 'delete':
                        _deleteDocument(document);
                        break;
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'view',
                      child: Row(
                        children: [
                          Icon(Icons.visibility, size: 18),
                          SizedBox(width: 8),
                          Text('Voir'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit, size: 18),
                          SizedBox(width: 8),
                          Text('Modifier'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete,
                              size: 18, color: AppTheme.errorColor),
                          SizedBox(width: 8),
                          Text('Supprimer',
                              style: TextStyle(color: AppTheme.errorColor)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Details section
            if (document.gender != null ||
                document.registrationNumber != null ||
                document.jobTitle != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.cardColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    if (document.gender != null)
                      _buildInfoRow(Icons.person, 'Genre', document.gender!),
                    if (document.registrationNumber != null)
                      _buildInfoRow(Icons.badge, 'Matricule',
                          document.registrationNumber!),
                    if (document.jobTitle != null)
                      _buildInfoRow(Icons.work, 'Poste', document.jobTitle!),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 12),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pushNamed(
                        context,
                        '/view_medical_document',
                        arguments: {'documentId': document.id},
                      );
                    },
                    icon: const Icon(Icons.visibility, size: 16),
                    label: const Text('Voir'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.primaryColor,
                      side: const BorderSide(color: AppTheme.primaryColor),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pushNamed(
                        context,
                        '/edit_medical_document',
                        arguments: {'document': document},
                      );
                    },
                    icon: const Icon(Icons.edit, size: 16),
                    label: const Text('Modifier'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: AppTheme.textOnPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(
            icon,
            size: 16,
            color: AppTheme.textSecondary,
          ),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
