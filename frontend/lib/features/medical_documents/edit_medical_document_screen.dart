import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';

import '../../shared/config/app_theme.dart';
import '../../shared/models/medical_document.dart';
import '../../shared/services/api_service.dart';

class EditMedicalDocumentScreen extends StatefulWidget {
  final MedicalDocument document;

  const EditMedicalDocumentScreen({
    super.key,
    required this.document,
  });

  @override
  State<EditMedicalDocumentScreen> createState() =>
      _EditMedicalDocumentScreenState();
}

class _EditMedicalDocumentScreenState extends State<EditMedicalDocumentScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // Identity controllers
  late final TextEditingController _firstNameController;
  late final TextEditingController _lastNameController;
  late final TextEditingController _identityNumberController;
  late final TextEditingController _phoneController;
  late final TextEditingController _birthDateController;
  late final TextEditingController _birthLocationController;
  late final TextEditingController _jobTitleController;
  late final TextEditingController _registrationNumberController;
  late final TextEditingController _entryDateController;

  // Medical examination controllers
  late final TextEditingController _medicalExaminationDateController;
  late final TextEditingController _doctorController;
  late final TextEditingController _heightController;
  late final TextEditingController _weightController;
  late final TextEditingController _bloodTypeController;
  late final TextEditingController _leftEyeFarVisionController;
  late final TextEditingController _rightEyeFarVisionController;
  late final TextEditingController _leftEyeNearVisionController;
  late final TextEditingController _rightEyeNearVisionController;

  // Medical history controllers
  late final TextEditingController _congenitalDisordersController;
  late final TextEditingController _diseasesController;
  late final TextEditingController _surgicalInterventionsController;
  late final TextEditingController _workAccidentsController;

  // Family history controllers
  late final TextEditingController _ascendantsHistoryController;
  late final TextEditingController _spouseHistoryController;
  late final TextEditingController _childrenHistoryController;

  // Medical conclusions controllers
  late final TextEditingController _medicalConclusionsController;
  late final TextEditingController _doctorObservationsController;

  // System details controllers
  late final TextEditingController _teethController;
  late final TextEditingController _integumentsController;
  late final TextEditingController _musculoskeletalController;
  late final TextEditingController _neurologicalController;

  // Dropdown values
  late String _selectedGender;
  late String _selectedBloodSign;
  late String _selectedWorkAbility;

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

  // File management
  List<PlatformFile> _selectedFiles = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
    _populateControllers();
  }

  void _initializeControllers() {
    _firstNameController = TextEditingController();
    _lastNameController = TextEditingController();
    _identityNumberController = TextEditingController();
    _phoneController = TextEditingController();
    _birthDateController = TextEditingController();
    _birthLocationController = TextEditingController();
    _jobTitleController = TextEditingController();
    _registrationNumberController = TextEditingController();
    _entryDateController = TextEditingController();
    _medicalExaminationDateController = TextEditingController();
    _doctorController = TextEditingController();
    _heightController = TextEditingController();
    _weightController = TextEditingController();
    _bloodTypeController = TextEditingController();
    _leftEyeFarVisionController = TextEditingController();
    _rightEyeFarVisionController = TextEditingController();
    _leftEyeNearVisionController = TextEditingController();
    _rightEyeNearVisionController = TextEditingController();
    _congenitalDisordersController = TextEditingController();
    _diseasesController = TextEditingController();
    _surgicalInterventionsController = TextEditingController();
    _workAccidentsController = TextEditingController();
    _ascendantsHistoryController = TextEditingController();
    _spouseHistoryController = TextEditingController();
    _childrenHistoryController = TextEditingController();
    _medicalConclusionsController = TextEditingController();
    _doctorObservationsController = TextEditingController();
    _teethController = TextEditingController();
    _integumentsController = TextEditingController();
    _musculoskeletalController = TextEditingController();
    _neurologicalController = TextEditingController();
  }

  void _populateControllers() {
    final doc = widget.document;

    _firstNameController.text = doc.firstName;
    _lastNameController.text = doc.lastName;
    _identityNumberController.text = doc.identityNumber ?? '';
    _phoneController.text = doc.phone ?? '';
    _birthDateController.text = doc.birthDate ?? '';
    _birthLocationController.text = doc.birthLocation ?? '';
    _jobTitleController.text = doc.jobTitle ?? '';
    _registrationNumberController.text = doc.registrationNumber ?? '';
    _entryDateController.text = doc.entryDateToCompany ?? '';
    _medicalExaminationDateController.text = doc.medicalExaminationDate ?? '';
    _doctorController.text = doc.doctor ?? '';
    _heightController.text = doc.height?.toString() ?? '';
    _weightController.text = doc.weight?.toString() ?? '';
    _bloodTypeController.text = doc.bloodType ?? '';
    _leftEyeFarVisionController.text = doc.leftEyeFarVision ?? '';
    _rightEyeFarVisionController.text = doc.rightEyeFarVision ?? '';
    _leftEyeNearVisionController.text = doc.leftEyeNearVision ?? '';
    _rightEyeNearVisionController.text = doc.rightEyeNearVision ?? '';
    _congenitalDisordersController.text = doc.congenitalDisorders ?? '';
    _diseasesController.text = doc.diseases ?? '';
    _surgicalInterventionsController.text = doc.surgicalInterventions ?? '';
    _workAccidentsController.text = doc.workAccidents ?? '';
    _ascendantsHistoryController.text = doc.ascendantsHistory ?? '';
    _spouseHistoryController.text = doc.spouseHistory ?? '';
    _childrenHistoryController.text = doc.childrenHistory ?? '';
    _medicalConclusionsController.text = doc.medicalConclusions ?? '';
    _doctorObservationsController.text = doc.doctorObservations ?? '';
    _teethController.text = doc.teeth ?? '';
    _integumentsController.text = doc.integuments ?? '';
    _musculoskeletalController.text = doc.musculoskeletalSystem ?? '';
    _neurologicalController.text = doc.neuropsyche ?? '';

    _selectedGender = _mapGenderToCode(doc.gender) ?? 'M';
    _selectedBloodSign = doc.bloodSign ?? '+';
    _selectedWorkAbility = doc.workAbility ?? 'APTE';
  }

  String? _mapGenderToCode(String? gender) {
    if (gender == null) return null;
    switch (gender.toLowerCase()) {
      case 'male':
      case 'masculin':
      case 'm':
        return 'M';
      case 'female':
      case 'féminin':
      case 'feminin':
      case 'f':
        return 'F';
      default:
        return gender.length == 1 ? gender.toUpperCase() : 'M';
    }
  }

  @override
  void dispose() {
    // Dispose all controllers
    _firstNameController.dispose();
    _lastNameController.dispose();
    _identityNumberController.dispose();
    _phoneController.dispose();
    _birthDateController.dispose();
    _birthLocationController.dispose();
    _jobTitleController.dispose();
    _registrationNumberController.dispose();
    _entryDateController.dispose();
    _medicalExaminationDateController.dispose();
    _doctorController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _bloodTypeController.dispose();
    _leftEyeFarVisionController.dispose();
    _rightEyeFarVisionController.dispose();
    _leftEyeNearVisionController.dispose();
    _rightEyeNearVisionController.dispose();
    _congenitalDisordersController.dispose();
    _diseasesController.dispose();
    _surgicalInterventionsController.dispose();
    _workAccidentsController.dispose();
    _ascendantsHistoryController.dispose();
    _spouseHistoryController.dispose();
    _childrenHistoryController.dispose();
    _medicalConclusionsController.dispose();
    _doctorObservationsController.dispose();
    _teethController.dispose();
    _integumentsController.dispose();
    _musculoskeletalController.dispose();
    _neurologicalController.dispose();
    super.dispose();
  }

  Future<void> _selectFiles() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'jpg', 'jpeg', 'png', 'gif'],
      );

      if (result != null) {
        setState(() {
          _selectedFiles.addAll(result.files);
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de la sélection des fichiers: $e')),
      );
    }
  }

  void _removeFile(int index) {
    setState(() {
      _selectedFiles.removeAt(index);
    });
  }

  Future<void> _updateMedicalDocument() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final apiService = Provider.of<ApiService>(context, listen: false);

      // Create updated medical document object
      final updatedDocument = widget.document.copyWith(
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        identityNumber: _identityNumberController.text.trim(),
        phone: _phoneController.text.trim(),
        gender: _selectedGender,
        birthDate: _birthDateController.text.trim(),
        birthLocation: _birthLocationController.text.trim(),
        jobTitle: _jobTitleController.text.trim(),
        registrationNumber: _registrationNumberController.text.trim(),
        entryDateToCompany: _entryDateController.text.trim(),
        congenitalDisorders: _congenitalDisordersController.text.trim(),
        diseases: _diseasesController.text.trim(),
        surgicalInterventions: _surgicalInterventionsController.text.trim(),
        workAccidents: _workAccidentsController.text.trim(),
        ascendantsHistory: _ascendantsHistoryController.text.trim(),
        spouseHistory: _spouseHistoryController.text.trim(),
        childrenHistory: _childrenHistoryController.text.trim(),
        medicalExaminationDate: _medicalExaminationDateController.text.trim(),
        doctor: _doctorController.text.trim(),
        height: _heightController.text.trim(),
        weight: _weightController.text.trim(),
        bloodType: _bloodTypeController.text.trim(),
        bloodSign: _selectedBloodSign,
        leftEyeFarVision: _leftEyeFarVisionController.text.trim(),
        rightEyeFarVision: _rightEyeFarVisionController.text.trim(),
        leftEyeNearVision: _leftEyeNearVisionController.text.trim(),
        rightEyeNearVision: _rightEyeNearVisionController.text.trim(),
        workAbility: _selectedWorkAbility,
        medicalConclusions: _medicalConclusionsController.text.trim(),
        doctorObservations: _doctorObservationsController.text.trim(),
        teeth: _teethController.text.trim(),
        integuments: _integumentsController.text.trim(),
        musculoskeletalSystem: _musculoskeletalController.text.trim(),
        neuropsyche: _neurologicalController.text.trim(),
      );

      // Call API to update medical document
      final documentData = updatedDocument.toJson();
      await apiService.updateMedicalDocumentById(
          widget.document.id, documentData);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Document médical mis à jour avec succès'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.of(context).pop();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors de la mise à jour: $e'),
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

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? hint,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide:
                const BorderSide(color: AppTheme.primaryColor, width: 2),
          ),
          filled: true,
          fillColor: Colors.grey[50],
        ),
        maxLines: maxLines,
        keyboardType: keyboardType,
        validator: validator,
      ),
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String value,
    required List<DropdownMenuItem<String>> items,
    required void Function(String?) onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<String>(
        value: value,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide:
                const BorderSide(color: AppTheme.primaryColor, width: 2),
          ),
          filled: true,
          fillColor: Colors.grey[50],
        ),
        items: items,
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildDateField({
    required TextEditingController controller,
    required String label,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide:
                const BorderSide(color: AppTheme.primaryColor, width: 2),
          ),
          filled: true,
          fillColor: Colors.grey[50],
          suffixIcon: const Icon(Icons.calendar_today),
        ),
        readOnly: true,
        onTap: () async {
          final date = await showDatePicker(
            context: context,
            initialDate: DateTime.now(),
            firstDate: DateTime(1900),
            lastDate: DateTime.now().add(const Duration(days: 365)),
          );
          if (date != null) {
            controller.text = date.toIso8601String().split('T')[0];
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(
          'Modifier - ${widget.document.fullName}',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppTheme.textOnPrimary,
          ),
        ),
        backgroundColor: AppTheme.primaryColor,
        elevation: 0,
        actions: [
          if (_isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppTheme.textOnPrimary,
                  ),
                ),
              ),
            )
          else
            TextButton.icon(
              onPressed: _updateMedicalDocument,
              icon: const Icon(Icons.save, color: AppTheme.textOnPrimary),
              label: const Text(
                'Enregistrer',
                style: TextStyle(color: AppTheme.textOnPrimary),
              ),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Identity Section
              _buildSection(
                title: 'Identité et Informations Personnelles',
                sectionKey: 'identity',
                icon: Icons.person,
                children: [
                  _buildTextField(
                    controller: _firstNameController,
                    label: 'Prénom',
                    validator: (value) =>
                        value?.isEmpty == true ? 'Champ requis' : null,
                  ),
                  _buildTextField(
                    controller: _lastNameController,
                    label: 'Nom',
                    validator: (value) =>
                        value?.isEmpty == true ? 'Champ requis' : null,
                  ),
                  _buildTextField(
                    controller: _identityNumberController,
                    label: 'Numéro d\'identité',
                  ),
                  _buildDropdownField(
                    label: 'Genre',
                    value: _selectedGender,
                    items: const [
                      DropdownMenuItem(value: 'M', child: Text('Masculin')),
                      DropdownMenuItem(value: 'F', child: Text('Féminin')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _selectedGender = value;
                        });
                      }
                    },
                  ),
                  _buildDateField(
                      controller: _birthDateController,
                      label: 'Date de naissance'),
                  _buildTextField(
                    controller: _birthLocationController,
                    label: 'Lieu de naissance',
                  ),
                  _buildTextField(
                    controller: _phoneController,
                    label: 'Téléphone',
                    keyboardType: TextInputType.phone,
                  ),
                  _buildTextField(
                    controller: _jobTitleController,
                    label: 'Poste',
                  ),
                  _buildTextField(
                    controller: _registrationNumberController,
                    label: 'Numéro d\'enregistrement',
                  ),
                  _buildDateField(
                      controller: _entryDateController,
                      label: 'Date d\'entrée'),
                ],
              ),

              // Personal History Section
              _buildSection(
                title: 'Antécédents Personnels',
                sectionKey: 'personalHistory',
                icon: Icons.history,
                children: [
                  _buildTextField(
                    controller: _congenitalDisordersController,
                    label: 'Malformations congénitales',
                    maxLines: 3,
                  ),
                  _buildTextField(
                    controller: _diseasesController,
                    label: 'Maladies',
                    maxLines: 3,
                  ),
                  _buildTextField(
                    controller: _surgicalInterventionsController,
                    label: 'Interventions chirurgicales',
                    maxLines: 3,
                  ),
                  _buildTextField(
                    controller: _workAccidentsController,
                    label: 'Accidents de travail',
                    maxLines: 3,
                  ),
                ],
              ),

              // Family History Section
              _buildSection(
                title: 'Antécédents Familiaux',
                sectionKey: 'familyHistory',
                icon: Icons.family_restroom,
                children: [
                  _buildTextField(
                    controller: _ascendantsHistoryController,
                    label: 'Antécédents des ascendants',
                    maxLines: 3,
                  ),
                  _buildTextField(
                    controller: _spouseHistoryController,
                    label: 'Antécédents du conjoint',
                    maxLines: 3,
                  ),
                  _buildTextField(
                    controller: _childrenHistoryController,
                    label: 'Antécédents des enfants',
                    maxLines: 3,
                  ),
                ],
              ),

              // Medical Examination Section
              _buildSection(
                title: 'Examen Médical',
                sectionKey: 'medicalExams',
                icon: Icons.medical_services,
                children: [
                  _buildDateField(
                      controller: _medicalExaminationDateController,
                      label: 'Date d\'examen'),
                  _buildTextField(
                    controller: _doctorController,
                    label: 'Médecin',
                  ),
                  _buildTextField(
                    controller: _heightController,
                    label: 'Taille (cm)',
                    keyboardType: TextInputType.number,
                  ),
                  _buildTextField(
                    controller: _weightController,
                    label: 'Poids (kg)',
                    keyboardType: TextInputType.number,
                  ),
                  _buildTextField(
                    controller: _bloodTypeController,
                    label: 'Groupe sanguin',
                  ),
                  _buildDropdownField(
                    label: 'Rhésus',
                    value: _selectedBloodSign,
                    items: const [
                      DropdownMenuItem(value: '+', child: Text('Positif')),
                      DropdownMenuItem(value: '-', child: Text('Négatif')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _selectedBloodSign = value;
                        });
                      }
                    },
                  ),
                  const Text(
                    'Vision',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildTextField(
                    controller: _leftEyeFarVisionController,
                    label: 'Œil gauche (loin)',
                  ),
                  _buildTextField(
                    controller: _rightEyeFarVisionController,
                    label: 'Œil droit (loin)',
                  ),
                  _buildTextField(
                    controller: _leftEyeNearVisionController,
                    label: 'Œil gauche (près)',
                  ),
                  _buildTextField(
                    controller: _rightEyeNearVisionController,
                    label: 'Œil droit (près)',
                  ),
                ],
              ),

              // System Details Section
              _buildSection(
                title: 'Détails des Systèmes',
                sectionKey: 'systemDetails',
                icon: Icons.psychology,
                children: [
                  _buildTextField(
                    controller: _teethController,
                    label: 'Dents',
                    maxLines: 2,
                  ),
                  _buildTextField(
                    controller: _integumentsController,
                    label: 'Téguments',
                    maxLines: 2,
                  ),
                  _buildTextField(
                    controller: _musculoskeletalController,
                    label: 'Système musculo-squelettique',
                    maxLines: 3,
                  ),
                  _buildTextField(
                    controller: _neurologicalController,
                    label: 'Système neurologique',
                    maxLines: 3,
                  ),
                ],
              ),

              // Conclusions Section
              _buildSection(
                title: 'Conclusions Médicales',
                sectionKey: 'conclusions',
                icon: Icons.assignment_turned_in,
                children: [
                  _buildDropdownField(
                    label: 'Aptitude au travail',
                    value: _selectedWorkAbility,
                    items: const [
                      DropdownMenuItem(value: 'APTE', child: Text('Apte')),
                      DropdownMenuItem(value: 'INAPTE', child: Text('Inapte')),
                      DropdownMenuItem(
                          value: 'APTE_AVEC_RESERVE',
                          child: Text('Apte avec réserve')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _selectedWorkAbility = value;
                        });
                      }
                    },
                  ),
                  _buildTextField(
                    controller: _medicalConclusionsController,
                    label: 'Conclusions médicales',
                    maxLines: 4,
                  ),
                  _buildTextField(
                    controller: _doctorObservationsController,
                    label: 'Observations du médecin',
                    maxLines: 4,
                  ),
                ],
              ),

              // Files Section
              _buildSection(
                title: 'Fichiers Joints',
                sectionKey: 'files',
                icon: Icons.attach_file,
                children: [
                  // Existing files
                  if (widget.document.additionalFiles?.isNotEmpty == true) ...[
                    const Text(
                      'Fichiers existants:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...widget.document.additionalFiles!
                        .map((file) => Card(
                              child: ListTile(
                                leading: Icon(
                                  Icons.insert_drive_file,
                                  color: AppTheme.primaryColor,
                                ),
                                title: Text(file.fileName),
                                subtitle:
                                    Text(file.contentType ?? 'Type inconnu'),
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete,
                                      color: Colors.red),
                                  onPressed: () {
                                    // TODO: Implement file deletion
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                          content: Text(
                                              'Suppression de ${file.fileName}')),
                                    );
                                  },
                                ),
                              ),
                            ))
                        .toList(),
                    const SizedBox(height: 16),
                  ],

                  // File upload section
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey[300]!),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.cloud_upload,
                          size: 48,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Ajouter de nouveaux fichiers',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton.icon(
                          onPressed: _selectFiles,
                          icon: const Icon(Icons.folder_open),
                          label: const Text('Parcourir'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryColor,
                            foregroundColor: AppTheme.textOnPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'PDF, DOC, DOCX, JPG, PNG, GIF (max 10MB)',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_selectedFiles.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    const Text(
                      'Nouveaux fichiers:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...List.generate(_selectedFiles.length, (index) {
                      final file = _selectedFiles[index];
                      return Card(
                        child: ListTile(
                          leading: Icon(
                            Icons.insert_drive_file,
                            color: AppTheme.primaryColor,
                          ),
                          title: Text(file.name),
                          subtitle: Text(
                              '${(file.size / 1024 / 1024).toStringAsFixed(1)} MB'),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _removeFile(index),
                          ),
                        ),
                      );
                    }),
                  ],
                ],
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
