import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../shared/models/appointment.dart';
import '../../shared/models/employee.dart';
import '../../shared/models/user.dart';
import '../../shared/models/nurse_dashboard_data.dart';
import '../../shared/models/stats.dart';
import '../../shared/services/api_service.dart';
import '../../shared/services/auth_service.dart';
import '../../shared/widgets/appointment_proposal_dialog.dart';
import '../notifications/notification_screen.dart';
import '../appointments/obligatory_visit_planning_screen.dart';
import '../profile/profile_screen.dart';
import '../medical_records/medical_records_screen.dart';

class NurseDashboardScreen extends StatefulWidget {
  final User user;
  const NurseDashboardScreen({super.key, required this.user});

  @override
  State<NurseDashboardScreen> createState() => _NurseDashboardScreenState();
}

class _NurseDashboardScreenState extends State<NurseDashboardScreen>
    with SingleTickerProviderStateMixin {
  late Future<NurseDashboardData> _dashboardDataFuture;
  late ApiService _apiService;

  late AnimationController _animationController;
  late Animation<Color?> _colorAnimation;

  @override
  void initState() {
    super.initState();
    _apiService = Provider.of<ApiService>(context, listen: false);
    _dashboardDataFuture = _loadData();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _colorAnimation = ColorTween(
      begin: Colors.red,
      end: Colors.deepOrange,
    ).animate(_animationController);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<NurseDashboardData> _loadData() {
    return _apiService.getNurseDashboardData();
  }

  void _reloadData() {
    setState(() {
      _dashboardDataFuture = _loadData();
    });
  }

  void _logout() {
    Provider.of<AuthService>(context, listen: false).logout();
  }

  Future<void> _confirmAppointment(int appointmentId) async {
    try {
      await _apiService.updateAppointmentStatus(appointmentId, 'CONFIRMED');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Rendez-vous confirmé avec succès.'),
            backgroundColor: Colors.green),
      );
      _reloadData();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Erreur lors de la confirmation: $e'),
            backgroundColor: Theme.of(context).colorScheme.error),
      );
    }
  }

  Future<void> _proposeAppointmentSlot(Appointment appointment) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (BuildContext context) =>
          AppointmentProposalDialog(appointment: appointment),
    );

    if (result != null && mounted) {
      try {
        await _apiService.proposeAppointmentSlot(
          appointmentId: appointment.id,
          proposedDate: result['proposedDate'],
          comments: result['reason'],
          visitMode: result['visitMode'],
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Proposition envoyée avec succès.'),
                backgroundColor: Colors.green),
          );
          _reloadData();
        }
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Erreur lors de la proposition: $e'),
              backgroundColor: Theme.of(context).colorScheme.error),
        );
      }
    }
  }

  Future<void> _navigateToNotifications() async {
    try {
      final notifications = await _apiService.getNotifications();
      if (!mounted) return;
      Navigator.of(context).push(MaterialPageRoute(
        builder: (context) =>
            NotificationScreen(initialNotifications: notifications),
      ));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Erreur: ${e.toString()}'),
            backgroundColor: Colors.red),
      );
    }
  }

  void _showComingSoon(String feature) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature: bientôt disponible'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      drawer: _buildDrawer(),
      appBar: AppBar(
        backgroundColor: Colors.teal,
        elevation: 0,
        toolbarHeight: 0,
      ),
      body: _buildBody(),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  Widget _buildBody() {
    return FutureBuilder<NurseDashboardData>(
      future: _dashboardDataFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child:
                Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text('Erreur: ${snapshot.error}',
                  style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 16),
              ElevatedButton(
                  onPressed: _reloadData, child: const Text('Réessayer')),
            ]),
          );
        }
        if (!snapshot.hasData) {
          return Center(
            child:
                Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Text('Aucune donnée disponible.'),
              const SizedBox(height: 16),
              ElevatedButton(
                  onPressed: _reloadData, child: const Text('Actualiser')),
            ]),
          );
        }

        final data = snapshot.data!;
        return RefreshIndicator(
          onRefresh: () async => _reloadData(),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(data.employee, data.unreadNotifications),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 30),
                      _buildQuickStats(data.stats),
                      _buildDashboardMenu(
                          data.pendingAppointments, data.todayAppointments),
                      const SizedBox(height: 120), // Extra space for FAB overlap
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(Employee? employee, int unreadNotifications) {
    final theme = Theme.of(context);
    final displayName = widget.user.username;

    return AnimatedBuilder(
      animation: _colorAnimation,
      builder: (context, child) {
        return Container(
          padding:
              const EdgeInsets.only(top: 40, left: 16, right: 16, bottom: 16),
          decoration: BoxDecoration(
            color: _colorAnimation.value,
          ),
          child: child,
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Builder(
                builder: (context) => IconButton(
                  icon: const Icon(Icons.menu, color: Colors.white, size: 30),
                  onPressed: () => Scaffold.of(context).openDrawer(),
                  tooltip: 'Menu',
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () {
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (context) => ProfileScreen(user: widget.user),
                  ));
                },
                child: const CircleAvatar(
                  radius: 24,
                  backgroundColor: Colors.white24,
                  child: Icon(Icons.person, color: Colors.white, size: 28),
                ),
              ),
              const SizedBox(width: 8),
              Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_outlined,
                        color: Colors.white, size: 30),
                    onPressed: _navigateToNotifications,
                  ),
                  if (unreadNotifications > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                            color: Colors.red, shape: BoxShape.circle),
                        child: Text('$unreadNotifications',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold)),
                      ),
                    ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.logout, color: Colors.white, size: 30),
                onPressed: _logout,
                tooltip: 'Déconnexion',
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text('Bonjour, $displayName',
              style: theme.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 4),
          Text('Bienvenue sur votre tableau de bord.',
              style:
                  theme.textTheme.titleMedium?.copyWith(color: Colors.white70)),
        ],
      ),
    );
  }

  Widget _buildQuickStats(Stats? stats) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Aperçu Rapide',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.bold, color: Colors.black87)),
        GridView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 1.3,
          ),
          children: [
            _buildStatCard('En Attente', stats?.pendingCount ?? 0,
                Icons.hourglass_empty, Colors.red),
            _buildStatCard('Confirmés', stats?.confirmedCount ?? 0,
                Icons.check_circle_outline, Colors.green.shade600),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(String label, int value, IconData icon, Color color) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        CircleAvatar(
          backgroundColor: color,
          radius: 22,
          child: Icon(icon, color: Colors.white, size: 18),
        ),
        const SizedBox(height: 4),
        Text(
          value.toString(),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
        FittedBox(
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }

  void _openAlertsModal(List<Appointment> appointments) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        builder: (context, scrollController) => SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.all(16.0),
          child: _buildAlertsSection(appointments),
        ),
      ),
    );
  }

  void _openTodayAppointmentsModal(List<Appointment> appointments) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        builder: (context, scrollController) => SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.all(16.0),
          child: _buildRecentActivity(appointments),
        ),
      ),
    );
  }

  Widget _buildDashboardMenu(List<Appointment> pendingAppointments,
      List<Appointment> todayAppointments) {
    final screenWidth = MediaQuery.of(context).size.width;
    final double tileHeight = screenWidth < 380 ? 160 : 140;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Menu',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.bold, color: Colors.black87)),
        const SizedBox(height: 16),
        GridView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            mainAxisExtent: tileHeight, // responsive fixed height
          ),
          children: [
            _buildActionTile(
              icon: Icons.medical_services_outlined,
              label: 'Consultations',
              color: Colors.blue,
              onTap: () => _showComingSoon('Consultations'),
            ),
            _buildActionTile(
              icon: Icons.folder_outlined,
              label: 'Dossiers',
              color: Colors.green,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const MedicalRecordsScreen(),
                  ),
                );
              },
            ),
            _buildActionTile(
              icon: Icons.inventory_2_outlined,
              label: 'Stock',
              color: Colors.orange,
              onTap: () => _showComingSoon('Stock'),
            ),
            _buildActionTile(
              icon: Icons.settings_outlined,
              label: 'Paramètres',
              color: Colors.purple,
              onTap: () => _showComingSoon('Paramètres'),
            ),
            _buildActionTile(
              onTap: () => _openAlertsModal(pendingAppointments),
              icon: Icons.notifications_outlined,
              label: 'Alertes',
              color: Colors.red,
            ),
            _buildActionTile(
              onTap: () => _openTodayAppointmentsModal(todayAppointments),
              icon: Icons.calendar_today_outlined,
              label: 'Rendez-vous aujourd\'hui',
              color: Colors.redAccent,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 0.5,
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(icon, size: 28, color: color),
              const SizedBox(height: 6),
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  softWrap: true,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontWeight: FontWeight.w600, fontSize: 11.0, height: 1.0, letterSpacing: -0.1),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAlertsSection(List<Appointment> appointments) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Demandes en Attente',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.bold, color: Colors.black87)),
        const SizedBox(height: 16),
        if (appointments.isEmpty)
          const Card(
              child: Padding(
                  padding: EdgeInsets.all(32.0),
                  child: Center(child: Text('Aucune demande en attente.'))))
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: appointments.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final appointment = appointments[index];
              return Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    ListTile(
                      leading:
                          const CircleAvatar(child: Icon(Icons.person_outline)),
                      title: Text(appointment.employeeEmail,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(
                          'Type: ${appointment.type}\nDemandé le: ${DateFormat('dd/MM/yyyy').format(appointment.requestedDateEmployee!)}'),
                      isThreeLine: true,
                    ),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8.0, vertical: 4.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton.icon(
                              icon: const Icon(Icons.edit_calendar_outlined,
                                  size: 18),
                              label: const Text('Proposer'),
                              onPressed: () =>
                                  _proposeAppointmentSlot(appointment)),
                          const SizedBox(width: 8),
                          ElevatedButton.icon(
                              icon: const Icon(Icons.check, size: 18),
                              label: const Text('Confirmer'),
                              onPressed: () =>
                                  _confirmAppointment(appointment.id),
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8)))),
                        ],
                      ),
                    )
                  ],
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _buildRecentActivity(List<Appointment> appointments) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Rendez-vous du Jour',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.bold, color: Colors.black87)),
        const SizedBox(height: 16),
        if (appointments.isEmpty)
          const Card(
              child: Padding(
                  padding: EdgeInsets.all(32.0),
                  child: Center(child: Text('Aucun RDV pour aujourd\'hui.'))))
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: appointments.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final appointment = appointments[index];
              return Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  leading: CircleAvatar(
                      backgroundColor: Colors.teal.withAlpha(25),
                      child:
                          const Icon(Icons.calendar_today, color: Colors.teal)),
                  title: Text(appointment.employeeName,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                      'RDV à ${DateFormat('HH:mm').format(appointment.appointmentDate!)} - ${appointment.type}'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {/* TODO: Navigate to details */},
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _buildFloatingActionButton() {
    return FloatingActionButton(
      onPressed: () {
        Navigator.of(context).push(
          MaterialPageRoute(
              builder: (context) => const ObligatoryVisitPlanningScreen()),
        );
      },
      backgroundColor: Colors.red,
      mini: true,
      child: const Icon(Icons.add, color: Colors.white),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: _colorAnimation.value, // Utilise la couleur animée
            ),
            child: const Text(
              'Menu OSHapp',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home_outlined),
            title: const Text('Accueil'),
            onTap: () {
              Navigator.pop(context); // Ferme le drawer
              // Naviguer vers l'accueil si nécessaire
            },
          ),
          ListTile(
            leading: const Icon(Icons.medical_services_outlined),
            title: const Text('Consultations'),
            onTap: () {
              Navigator.pop(context);
              // TODO: Naviguer vers l'écran des consultations
            },
          ),
          ListTile(
            leading: const Icon(Icons.folder_outlined),
            title: const Text('Dossiers'),
            onTap: () {
              Navigator.pop(context);
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const MedicalRecordsScreen(),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.inventory_2_outlined),
            title: const Text('Stock'),
            onTap: () {
              Navigator.pop(context);
              // TODO: Naviguer vers l'écran du stock
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: const Text('Paramètres'),
            onTap: () {
              Navigator.pop(context);
              // TODO: Naviguer vers l'écran des paramètres
            },
          ),
        ],
      ),
    );
  }
}
