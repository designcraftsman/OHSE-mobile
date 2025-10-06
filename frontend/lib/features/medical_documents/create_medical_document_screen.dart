import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';

import '../../shared/config/app_theme.dart';
import '../../shared/models/medical_document.dart';
import '../../shared/models/employee.dart';
import '../../shared/services/api_service.dart';
import '../../shared/services/auth_service.dart';

class CreateMedicalDocumentScreen extends StatefulWidget {
  final Employee? selectedEmployee;

  const CreateMedicalDocumentScreen({
    super.key,
    this.selectedEmployee,
  });

  @override
  State<CreateMedicalDocumentScreen> createState() =>
      _CreateMedicalDocumentScreenState();
}

class _CreateMedicalDocumentScreenState
    extends State<CreateMedicalDocumentScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // Identity controllers
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _identityNumberController = TextEditingController();
  final _phoneController = TextEditingController();
  final _birthDateController = TextEditingController();
  final _birthLocationController = TextEditingController();
  final _jobTitleController = TextEditingController();
  final _registrationNumberController = TextEditingController();
  final _entryDateController = TextEditingController();

  // Medical examination controllers
  final _medicalExaminationDateController = TextEditingController();
  final _doctorController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  final _bloodTypeController = TextEditingController();
  final _leftEyeFarVisionController = TextEditingController();
  final _rightEyeFarVisionController = TextEditingController();
  final _leftEyeNearVisionController = TextEditingController();
  final _rightEyeNearVisionController = TextEditingController();

  // Medical history controllers
  final _congenitalDisordersController = TextEditingController();
  final _diseasesController = TextEditingController();
  final _surgicalInterventionsController = TextEditingController();
  final _workAccidentsController = TextEditingController();

  // Family history controllers
  final _ascendantsHistoryController = TextEditingController();
  final _spouseHistoryController = TextEditingController();
  final _childrenHistoryController = TextEditingController();

  // Medical conclusions controllers
  final _medicalConclusionsController = TextEditingController();
  final _doctorObservationsController = TextEditingController();

  // System details controllers
  final _teethController = TextEditingController();
  final _integumentsController = TextEditingController();
  final _musculoskeletalController = TextEditingController();
  final _neurologicalController = TextEditingController();

  // Dropdown values
  String _selectedGender = 'M';
  String _selectedBloodSign = '+';
  String _selectedWorkAbility = 'APTE';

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
    if (widget.selectedEmployee != null) {
      _prefillEmployeeData(widget.selectedEmployee!);
    }
  }

  void _prefillEmployeeData(Employee employee) {
    _firstNameController.text = employee.firstName ?? '';
    _lastNameController.text = employee.lastName ?? '';
    _phoneController.text = employee.phoneNumber ?? '';
    _jobTitleController.text = employee.jobTitle ?? '';
    _identityNumberController.text = employee.cin ?? '';
    if (employee.birthDate != null) {
      _birthDateController.text =
          employee.birthDate!.toIso8601String().split('T')[0];
    }
    if (employee.hireDate != null) {
      _entryDateController.text =
          employee.hireDate!.toIso8601String().split('T')[0];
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

  Future<void> _saveMedicalDocument() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Create medical document object
      final medicalDocument = MedicalDocument(
        id: 0, // Will be set by backend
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
        // Initialize other fields with default values
        familyHistoryNote: '',
        otherAccidents: '',
        nonCompensableOccupationalDiseases: '',
        compensableOccupationalDiseases: '',
        poisoningOtherThanOccupationalPoisonings: '',
        collateralsHistory: '',
        subjectPresenting: '',
        leftEarHearing: '',
        rightEarHearing: '',
        spleen: '',
        lymphNodes: '',
        endocrinesGlands: '',
        tremor: '',
        balance: '',
        tendons: '',
        eyepieces: '',
        contagiousDiseases: '',
        serologicalReactions: '',
        respiratorySystem: const RespiratorySystem(
            rhino: '', pharynx: '', lungs: '', pleura: ''),
        circulatorySystem: const CirculatorySystem(
            heartAndVessels: '',
            pulse: '',
            bloodPressure: '',
            varicoseVeins: ''),
        abdomenDetails: const AbdomenDetails(
            stomach: '',
            intestines: '',
            liver: '',
            walls: '',
            hernias: '',
            ptosis: ''),
        genitourinarySystemDetails: const GenitourinarySystemDetails(
            urinary: '', genital: '', albumin: '', sugar: '', period: ''),
        workRecord: const WorkRecord(
          currentPosition: '',
          department: '',
          startDate: '',
          workConditions: '',
        ),
        specialExaminations: [],
        vaccinations: [],
        workHistory: [],
        additionalFiles: [],
      );

      // Call API to create medical document
      final apiService = Provider.of<ApiService>(context, listen: false);

      // Determine the employee ID (convert string to int if needed)
      int employeeId = 1; // Default employee ID
      if (widget.selectedEmployee?.id != null) {
        employeeId = int.tryParse(widget.selectedEmployee!.id) ?? 1;
      }

      // Convert MedicalDocument to Map for API
      final documentData = medicalDocument.toJson();

      await apiService.createMedicalDocument(employeeId, documentData);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Document médical créé avec succès'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.of(context).pop();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors de la création: $e'),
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
            borderSide: const BorderSide(
                color: Color.fromARGB(255, 228, 137, 0), width: 2),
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
      padding: const EdgeInsets.only(bottom: 12),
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
        title: const Text(
          'Nouveau Document Médical',
          style: TextStyle(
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
                padding: EdgeInsets.all(12),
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
              onPressed: _saveMedicalDocument,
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
          padding: const EdgeInsets.all(12),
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
                          'Glissez vos fichiers ici ou',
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
                      'Fichiers sélectionnés:',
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
