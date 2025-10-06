import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../shared/config/app_theme.dart';
import '../../shared/models/medical_document.dart';
import '../../shared/services/api_service.dart';

class ViewMedicalDocumentScreen extends StatefulWidget {
  final int documentId;

  const ViewMedicalDocumentScreen({
    super.key,
    required this.documentId,
  });

  @override
  State<ViewMedicalDocumentScreen> createState() =>
      _ViewMedicalDocumentScreenState();
}

class _ViewMedicalDocumentScreenState extends State<ViewMedicalDocumentScreen> {
  MedicalDocument? _document;
  bool _isLoading = true;

  // Collapsible sections state
  final Map<String, bool> _expandedSections = {
    'identity': true,
    'personalHistory': false,
    'familyHistory': false,
    'medicalExams': false,
    'systemDetails': false,
    'conclusions': false,
    'files': false,
  };

  @override
  void initState() {
    super.initState();
    _loadDocument();
  }

  Future<void> _loadDocument() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final apiService = Provider.of<ApiService>(context, listen: false);
      final document =
          await apiService.getMedicalDocumentById(widget.documentId);

      setState(() {
        _document = document;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors du chargement: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Widget _buildSection({
    required String title,
    required String sectionKey,
    required List<Widget> children,
    IconData icon = Icons.folder,
  }) {
    final isExpanded = _expandedSections[sectionKey] ?? false;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          InkWell(
            onTap: () {
              setState(() {
                _expandedSections[sectionKey] = !isExpanded;
              });
            },
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(12),
              topRight: Radius.circular(12),
            ),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(12),
                  topRight: const Radius.circular(12),
                  bottomLeft:
                      isExpanded ? Radius.zero : const Radius.circular(12),
                  bottomRight:
                      isExpanded ? Radius.zero : const Radius.circular(12),
                ),
              ),
              child: Row(
                children: [
                  Icon(icon, color: AppTheme.textOnPrimary, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        color: AppTheme.textOnPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: AppTheme.textOnPrimary,
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: children,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String? value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: AppTheme.primaryColor,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value?.isNotEmpty == true ? value! : 'Non renseigné',
            style: TextStyle(
              color:
                  value?.isNotEmpty == true ? Colors.black87 : Colors.grey[600],
              fontStyle: value?.isNotEmpty == true
                  ? FontStyle.normal
                  : FontStyle.italic,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String label, String? value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: AppTheme.primaryColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value?.isNotEmpty == true ? value! : 'Non renseigné',
            style: TextStyle(
              color:
                  value?.isNotEmpty == true ? Colors.black87 : Colors.grey[600],
              fontStyle: value?.isNotEmpty == true
                  ? FontStyle.normal
                  : FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(
          _document != null
              ? 'Document de ${_document!.fullName}'
              : 'Document Médical',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppTheme.textOnPrimary,
          ),
        ),
        backgroundColor: AppTheme.primaryColor,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _document != null
                ? () {
                    Navigator.pushNamed(
                      context,
                      '/edit_medical_document',
                      arguments: {'document': _document},
                    );
                  }
                : null,
            icon: const Icon(Icons.edit, color: AppTheme.textOnPrimary),
            tooltip: 'Modifier',
          ),
          IconButton(
            onPressed: _document != null
                ? () {
                    // TODO: Implement print/export functionality
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content:
                              Text('Fonction d\'exportation à implémenter')),
                    );
                  }
                : null,
            icon: const Icon(Icons.print, color: AppTheme.textOnPrimary),
            tooltip: 'Imprimer',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Chargement du document...'),
                ],
              ),
            )
          : _document == null
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 64,
                        color: Colors.red,
                      ),
                      SizedBox(height: 16),
                      Text(
                        'Document non trouvé',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // Identity Section
                      _buildSection(
                        title: 'Identité et Informations Personnelles',
                        sectionKey: 'identity',
                        icon: Icons.person,
                        children: [
                          _buildInfoRow('Prénom', _document!.firstName),
                          _buildInfoRow('Nom', _document!.lastName),
                          _buildInfoRow(
                              'N° Identité', _document!.identityNumber),
                          _buildInfoRow(
                              'Genre',
                              _document!.gender == 'M'
                                  ? 'Masculin'
                                  : 'Féminin'),
                          _buildInfoRow('Date naissance', _document!.birthDate),
                          _buildInfoRow(
                              'Lieu naissance', _document!.birthLocation),
                          _buildInfoRow('Téléphone', _document!.phone),
                          _buildInfoRow('Poste', _document!.jobTitle),
                          _buildInfoRow('N° Enregistrement',
                              _document!.registrationNumber),
                          _buildInfoRow(
                              'Date d\'entrée', _document!.entryDateToCompany),
                        ],
                      ),

                      // Personal History Section
                      _buildSection(
                        title: 'Antécédents Personnels',
                        sectionKey: 'personalHistory',
                        icon: Icons.history,
                        children: [
                          _buildInfoCard('Malformations congénitales',
                              _document!.congenitalDisorders),
                          _buildInfoCard('Maladies', _document!.diseases),
                          _buildInfoCard('Interventions chirurgicales',
                              _document!.surgicalInterventions),
                          _buildInfoCard(
                              'Accidents de travail', _document!.workAccidents),
                        ],
                      ),

                      // Family History Section
                      _buildSection(
                        title: 'Antécédents Familiaux',
                        sectionKey: 'familyHistory',
                        icon: Icons.family_restroom,
                        children: [
                          _buildInfoCard('Antécédents des ascendants',
                              _document!.ascendantsHistory),
                          _buildInfoCard('Antécédents du conjoint',
                              _document!.spouseHistory),
                          _buildInfoCard('Antécédents des enfants',
                              _document!.childrenHistory),
                        ],
                      ),

                      // Medical Examination Section
                      _buildSection(
                        title: 'Examen Médical',
                        sectionKey: 'medicalExams',
                        icon: Icons.medical_services,
                        children: [
                          _buildInfoRow('Date d\'examen',
                              _document!.medicalExaminationDate),
                          _buildInfoRow('Médecin', _document!.doctor),
                          _buildInfoRow(
                              'Taille', _document!.height?.toString()),
                          _buildInfoRow('Poids', _document!.weight?.toString()),
                          _buildInfoRow('Groupe sanguin', _document!.bloodType),
                          _buildInfoRow(
                              'Rhésus',
                              _document!.bloodSign == '+'
                                  ? 'Positif'
                                  : 'Négatif'),
                          const SizedBox(height: 16),
                          const Text(
                            'Vision',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                          const SizedBox(height: 8),
                          _buildInfoRow(
                              'Œil gauche (loin)', _document!.leftEyeFarVision),
                          _buildInfoRow(
                              'Œil droit (loin)', _document!.rightEyeFarVision),
                          _buildInfoRow('Œil gauche (près)',
                              _document!.leftEyeNearVision),
                          _buildInfoRow('Œil droit (près)',
                              _document!.rightEyeNearVision),
                        ],
                      ),

                      // System Details Section
                      _buildSection(
                        title: 'Détails des Systèmes',
                        sectionKey: 'systemDetails',
                        icon: Icons.psychology,
                        children: [
                          _buildInfoCard('Dents', _document!.teeth),
                          _buildInfoCard('Téguments', _document!.integuments),
                          _buildInfoCard('Système musculo-squelettique',
                              _document!.musculoskeletalSystem),
                          _buildInfoCard(
                              'Système neurologique', _document!.neuropsyche),
                        ],
                      ),

                      // Conclusions Section
                      _buildSection(
                        title: 'Conclusions Médicales',
                        sectionKey: 'conclusions',
                        icon: Icons.assignment_turned_in,
                        children: [
                          _buildInfoRow('Aptitude au travail',
                              _getWorkAbilityText(_document!.workAbility)),
                          _buildInfoCard('Conclusions médicales',
                              _document!.medicalConclusions),
                          _buildInfoCard('Observations du médecin',
                              _document!.doctorObservations),
                        ],
                      ),

                      // Files Section
                      _buildSection(
                        title: 'Fichiers Joints',
                        sectionKey: 'files',
                        icon: Icons.attach_file,
                        children: [
                          if (_document!.additionalFiles?.isNotEmpty ==
                              true) ...[
                            ..._document!.additionalFiles!
                                .map((file) => Card(
                                      child: ListTile(
                                        leading: Icon(
                                          _getFileIcon(file.fileName),
                                          color: AppTheme.primaryColor,
                                        ),
                                        title: Text(file.fileName),
                                        subtitle: Text(
                                            file.contentType ?? 'Type inconnu'),
                                        trailing: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            IconButton(
                                              icon:
                                                  const Icon(Icons.visibility),
                                              onPressed: () {
                                                // TODO: Implement file view
                                                ScaffoldMessenger.of(context)
                                                    .showSnackBar(
                                                  SnackBar(
                                                      content: Text(
                                                          'Visualisation de ${file.fileName}')),
                                                );
                                              },
                                            ),
                                            IconButton(
                                              icon: const Icon(Icons.download),
                                              onPressed: () {
                                                // TODO: Implement file download
                                                ScaffoldMessenger.of(context)
                                                    .showSnackBar(
                                                  SnackBar(
                                                      content: Text(
                                                          'Téléchargement de ${file.fileName}')),
                                                );
                                              },
                                            ),
                                          ],
                                        ),
                                      ),
                                    ))
                                .toList(),
                          ] else ...[
                            const Center(
                              child: Padding(
                                padding: EdgeInsets.all(32),
                                child: Column(
                                  children: [
                                    Icon(
                                      Icons.folder_open,
                                      size: 48,
                                      color: Colors.grey,
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      'Aucun fichier joint',
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),

                      const SizedBox(height: 32),
                    ],
                  ),
                ),
    );
  }

  String _getWorkAbilityText(String? workAbility) {
    switch (workAbility) {
      case 'APTE':
        return 'Apte';
      case 'INAPTE':
        return 'Inapte';
      case 'APTE_AVEC_RESERVE':
        return 'Apte avec réserve';
      default:
        return 'Non renseigné';
    }
  }

  IconData _getFileIcon(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();
    switch (extension) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'doc':
      case 'docx':
        return Icons.description;
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'gif':
        return Icons.image;
      default:
        return Icons.insert_drive_file;
    }
  }
}
