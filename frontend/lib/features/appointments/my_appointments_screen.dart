import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:oshapp/shared/models/appointment.dart';
import 'package:oshapp/shared/services/api_service.dart';
import 'package:oshapp/features/employee/appointment_consultation_screen.dart';
import 'package:oshapp/features/employee/appointment_validation_screen.dart';
import 'package:oshapp/shared/config/app_theme.dart';
import 'package:oshapp/shared/services/auth_service.dart';

class MyAppointmentsScreen extends StatefulWidget {
  const MyAppointmentsScreen({super.key});

  @override
  State<MyAppointmentsScreen> createState() => _MyAppointmentsScreenState();
}

class _MyAppointmentsScreenState extends State<MyAppointmentsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);
    final user = authService.user;

    if (user != null && user.roles.contains('ROLE_DOCTOR')) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Mes Rendez-vous'),
        ),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'Cette vue n\'est pas applicable pour le rôle de médecin.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Rendez-vous'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(text: 'En attente'),
            Tab(text: 'Proposés par le médecin et infirmier'),
            Tab(text: 'Confirmés'),
            Tab(text: 'Annulés'),
            Tab(text: 'Historique'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _AppointmentListView(statuses: ['REQUESTED', 'REQUESTED_EMPLOYEE']),
          _AppointmentListView(statuses: ['PROPOSED', 'PROPOSED_MEDICIN']),
          _AppointmentListView(statuses: ['CONFIRMED', 'OBLIGATORY']),
          _AppointmentListView(statuses: ['CANCELLED']),
          _AppointmentListView(statuses: ['COMPLETED']),
        ],
      ),
    );
  }
}

class _AppointmentListView extends StatefulWidget {
  final List<String> statuses;

  const _AppointmentListView({required this.statuses});

  @override
  _AppointmentListViewState createState() => _AppointmentListViewState();
}

class _AppointmentListViewState extends State<_AppointmentListView> {
  final List<Appointment> _appointments = [];
  final ScrollController _scrollController = ScrollController();
  late ApiService _apiService;

  bool _isInit = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // _scrollController.addListener(_onScroll);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isInit) {
      _apiService = Provider.of<ApiService>(context, listen: false);
      _loadAppointments(isRefresh: true);
      _isInit = false;
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // void _onScroll() {
  //   // Pagination logic removed as API no longer supports it.
  // }

  Future<void> _loadAppointments({bool isRefresh = false}) async {
    if (_isLoading) return;
    setState(() => _isLoading = true);

    // Always refresh the data from the API
    _appointments.clear();

    try {
      // Fetch all appointments and filter locally
      final allAppointments = await _apiService.getMyAppointments();
      final filteredAppointments = allAppointments
          .where((apt) => widget.statuses.contains(apt.status) ||
                          widget.statuses.contains(apt.statusUiCategory))
          .toList();

      setState(() {
        _appointments.addAll(filteredAppointments);
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur de chargement: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handleAction(String action, Appointment appointment) async {
    if (action == 'confirm') {
      await _apiCall(() => _apiService.confirmAppointment(appointment.id));
    } else if (action == 'cancel') {
      final motifController = TextEditingController();

      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Annuler le rendez-vous'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: motifController,
                    decoration:
                        const InputDecoration(labelText: 'Motif (facultatif)'),
                  ),
                ],
              ),
              actions: [
                TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: const Text('Retour')),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('Confirmer'),
                ),
              ],
            );
          },
        ),
      );

      if (confirmed == true) {
        final motif = motifController.text;
        await _apiCall(() => _apiService.cancelAppointment(appointment.id,
            reason: motif.isEmpty ? null : motif));
      }
    }
  }

  void _navigateToAppointmentDetails(Appointment appointment) {
    Widget destinationScreen;

    if (appointment.statusUiCategory == 'PROPOSED') {
      destinationScreen = AppointmentValidationScreen(appointment: appointment);
    } else {
      destinationScreen =
          AppointmentConsultationScreen(appointment: appointment);
    }

    Navigator.of(context)
        .push(
          MaterialPageRoute(builder: (context) => destinationScreen),
        )
        .then((_) => _loadAppointments());
  }

  Future<void> _apiCall(Future<dynamic> Function() serviceCall) async {
    final theme = Theme.of(context);
    showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator()));
    try {
      await serviceCall();
      if (mounted) {
        Navigator.of(context).pop(); // Close loading indicator
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Opération réussie!'),
          backgroundColor: AppTheme.primaryColor,
        ));
        _loadAppointments(); // Refresh the list
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop(); // Close loading indicator
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Erreur: ${e.toString()}'),
          backgroundColor: theme.colorScheme.error,
        ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_isLoading && _appointments.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_appointments.isEmpty) {
      return Center(
        child: Text('Aucun rendez-vous dans cette catégorie.',
            style: theme.textTheme.bodyLarge),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _loadAppointments(isRefresh: true),
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.all(16),
        itemCount: _appointments.length,
        itemBuilder: (context, index) {
          if (index >= _appointments.length) {
            return const Center(child: CircularProgressIndicator());
          }
          return _buildAppointmentCard(theme, _appointments[index]);
        },
      ),
    );
  }

  Widget _buildAppointmentCard(ThemeData theme, Appointment apt) {
    return GestureDetector(
      onTap: () => _navigateToAppointmentDetails(apt),
      child: Card(
        elevation: 3,
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCardHeader(theme, apt),
              const SizedBox(height: 12),
              
              // Informations employé
              _buildInfoRow(theme, Icons.person_outline, 'Employé:', apt.employeeName),
              if (apt.employeeEmail.isNotEmpty)
                _buildInfoRow(theme, Icons.email_outlined, 'Email:', apt.employeeEmail),
              
              // Mode de visite et type
              Row(
                children: [
                  Expanded(
                    child: _buildInfoRow(theme, Icons.category_outlined, 'Type:', apt.typeDisplay),
                  ),
                  Expanded(
                    child: _buildInfoRow(theme, Icons.meeting_room_outlined, 'Mode:', apt.visitModeDisplay),
                  ),
                ],
              ),
              
              // Personnel médical assigné
              if (apt.nurse != null) 
                _buildInfoRow(
                  theme, 
                  Icons.local_hospital_outlined, 
                  'Infirmier(e):', 
                  '${apt.nurse!.employee?.firstName ?? ''} ${apt.nurse!.employee?.lastName ?? ''}'.trim()
                ),
              if (apt.doctor != null)
                _buildInfoRow(
                  theme, 
                  Icons.medical_services_outlined, 
                  'Médecin:', 
                  '${apt.doctor!.employee?.firstName ?? ''} ${apt.doctor!.employee?.lastName ?? ''}'.trim()
                ),
              
              // Indicateur obligatoire
              if (apt.obligatory) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.red.withAlpha(38),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.warning_amber_rounded, size: 16, color: Colors.red[700]),
                      const SizedBox(width: 6),
                      Text(
                        'RENDEZ-VOUS OBLIGATOIRE',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.red[700],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              
              if (apt.reason != null && apt.reason!.isNotEmpty) ...[
                const SizedBox(height: 8),
                _buildInfoRow(theme, Icons.info_outline, 'Motif:', apt.reason!),
              ],
              
              const SizedBox(height: 8),
              _buildDateInfo(theme, apt),
              const SizedBox(height: 16),
              _buildActionButtons(theme, apt),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCardHeader(ThemeData theme, Appointment apt) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(apt.typeDisplay, style: theme.textTheme.titleLarge),
        ),
        const SizedBox(width: 8),
        Chip(
          label: Text(apt.statusUiDisplay),
          backgroundColor: apt.statusColor.withValues(alpha: 0.2),
          labelStyle: theme.textTheme.labelLarge
              ?.copyWith(color: apt.statusColor, fontWeight: FontWeight.bold),
          side: BorderSide.none,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        ),
      ],
    );
  }

  Widget _buildInfoRow(
      ThemeData theme, IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: theme.textTheme.bodySmall?.color),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(
              TextSpan(
                text: '$label ',
                style: theme.textTheme.bodyMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
                children: [
                  TextSpan(
                    text: value,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(fontWeight: FontWeight.normal),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateInfo(ThemeData theme, Appointment apt) {
    String label = '';
    DateTime? date;

    if (apt.statusUiCategory == 'PROPOSED' && apt.proposedDate != null) {
      label = 'Date proposée par le médecin: ';
      date = apt.proposedDate;
    } else if (apt.statusUiCategory == 'REQUESTED' &&
        apt.requestedDateEmployee != null) {
      label = 'Nouvelle date demandée: ';
      date = apt.requestedDateEmployee;
    } else if (apt.appointmentDate != null) {
      label = 'Date confirmée: ';
      date = apt.appointmentDate;
    } else if (apt.requestedDateEmployee != null) {
      label = 'Date demandée: ';
      date = apt.requestedDateEmployee;
    }

    if (date == null) {
      return Text('Date non spécifiée', style: theme.textTheme.bodyMedium);
    }

    return _buildDateRow(theme, label, date);
  }

  Widget _buildDateRow(ThemeData theme, String label, DateTime date) {
    return Row(
      children: [
        Icon(Icons.calendar_today_outlined,
            size: 16, color: theme.textTheme.bodySmall?.color),
        const SizedBox(width: 8),
        Text('$label ${DateFormat('dd/MM/yyyy à HH:mm').format(date)}',
            style: theme.textTheme.bodyMedium),
      ],
    );
  }

  Widget _buildActionButtons(ThemeData theme, Appointment apt) {
    List<Widget> buttons = [];

    if (apt.statusUiCategory == 'PROPOSED') {
      buttons.add(
        ElevatedButton(
          onPressed: () => _handleAction('confirm', apt),
          child: const Text('Confirmer'),
        ),
      );
    }

    if (apt.statusUiCategory == 'REQUESTED' || apt.statusUiCategory == 'CONFIRMED') {
      buttons.add(OutlinedButton(
        onPressed: () => _handleAction('cancel', apt),
        style: OutlinedButton.styleFrom(
          foregroundColor: theme.colorScheme.error,
        ),
        child: const Text('Annuler'),
      ));
    }

    if (buttons.isEmpty) {
      return const SizedBox.shrink();
    }
    return Row(mainAxisAlignment: MainAxisAlignment.end, children: buttons);
  }
}
