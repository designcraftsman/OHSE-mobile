import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:provider/provider.dart';

import 'dart:async';

import 'package:oshapp/shared/models/activity.dart';
import 'package:oshapp/shared/models/alert.dart';
import 'package:oshapp/shared/models/employee.dart';
import 'package:oshapp/shared/models/user.dart';
import 'package:oshapp/shared/services/api_service.dart';
import 'package:oshapp/shared/services/auth_service.dart';

import 'package:oshapp/shared/widgets/dashboard_card.dart';
import 'package:oshapp/shared/widgets/error_display.dart';

import 'package:oshapp/shared/widgets/activity_card.dart';
import 'package:oshapp/features/hr/employee_list_screen.dart';
import 'package:oshapp/features/hr/medical_certificates_screen.dart';
import 'package:oshapp/features/hr/work_accidents_screen.dart';
import 'package:oshapp/features/hr/request_mandatory_visits_screen.dart';

import 'package:oshapp/features/settings/settings_screen.dart';
import 'package:oshapp/features/medical_records/medical_records_screen.dart';
import 'package:oshapp/features/profile/profile_screen.dart';

// Helper class to hold all dashboard data
class RhDashboardData {
  final Employee employee;
  final Map<String, dynamic> stats;
  final List<Alert> alerts;
  final List<Activity> activities;

  RhDashboardData({
    required this.employee,
    required this.stats,
    required this.alerts,
    required this.activities,
  });
}

class RHDashboardScreen extends StatefulWidget {
  final User user;

  const RHDashboardScreen({super.key, required this.user});
  @override
  State<RHDashboardScreen> createState() => _RHDashboardScreenState();
}

class _RHDashboardScreenState extends State<RHDashboardScreen>
    with SingleTickerProviderStateMixin {
  void _logout() {
    Provider.of<AuthService>(context, listen: false).logout();
  }

  Future<RhDashboardData?>? _dashboardDataFuture;
  late final ApiService _apiService;
  late final AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _apiService = Provider.of<ApiService>(context, listen: false);
    _dashboardDataFuture = _loadData();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
  }

  Future<RhDashboardData?> _loadData() async {
    final employee = widget.user.employee;

    if (employee == null) {
      return null; // Don't throw, allows UI to build essential parts
    }

    try {
      final stats = await _apiService.getRhDashboardStatistics();
      final alerts = await _apiService.getRhDashboardAlerts();
      final activities = await _apiService.getRhDashboardActivities();

      return RhDashboardData(
        employee: employee,
        stats: stats,
        alerts: alerts,
        activities: activities,
      );
    } catch (e) {
      debugPrint('Error loading non-essential RH dashboard data: $e');
      return null; // Return null to show error in the UI for optional parts
    }
  }

  Future<void> _reloadData() async {
    setState(() {
      _dashboardDataFuture = _loadData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: _buildDrawer(),
      body: RefreshIndicator(
        onRefresh: _reloadData,
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              expandedHeight: 120.0,
              backgroundColor: Colors.green,
              leading: Builder(
                builder: (context) => IconButton(
                  icon: const Icon(Icons.menu),
                  color: Colors.white,
                  onPressed: () => Scaffold.of(context).openDrawer(),
                  tooltip: 'Menu',
                ),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.person_outline),
                  color: Colors.white,
                  onPressed: () =>
                      _navigateToScreen(ProfileScreen(user: widget.user)),
                  tooltip: 'Profil',
                ),
                IconButton(
                  icon: const Icon(Icons.logout),
                  color: Colors.white,
                  onPressed: _logout,
                  tooltip: 'Déconnexion',
                ),
                // _buildPopupMenu(context),
              ],
              flexibleSpace: FlexibleSpaceBar(
                titlePadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                title: FutureBuilder<RhDashboardData?>(
                  future: _dashboardDataFuture,
                  builder: (context, snapshot) {
                    final email = widget.user.email;
                    return Text(
                      'Bonjour, $email',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(color: Colors.white),
                    );
                  },
                ),
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0xFF2E7D32), // green 800
                        Color(0xFF43A047), // green 600
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
              ),
            ),
            FutureBuilder<RhDashboardData?>(
              future: _dashboardDataFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SliverFillRemaining(
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                if (snapshot.data == null) {
                  return SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: ErrorDisplay(
                          message:
                              'Votre compte RH n\'est pas associé à un profil employé. Certaines fonctionnalités sont désactivées. Veuillez contacter l\'administrateur.',
                          onRetry: _reloadData,
                        ),
                      ),
                    ),
                  );
                }

                final data = snapshot.data!;
                return SliverList(
                  delegate: SliverChildListDelegate([
                    _buildSectionHeader(context, 'Statistiques Clés'),
                    _buildQuickStats(context, data.stats),
                    _buildSectionHeader(context, 'Actions'),
                    _buildMainActions(context),
                    _buildSectionHeader(context, 'Activités Récentes'),
                    _buildRecentActivity(context, data.activities),
                    _buildAlertsSection(context, data.alerts),
                  ]),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  // PopupMenuButton<String> _buildPopupMenu(BuildContext context) {
  //   return PopupMenuButton<String>(
  //     onSelected: (value) {
  //       switch (value) {
  //         case 'profile':
  //           _navigateToScreen(ProfileScreen(user: widget.user));
  //           break;
  //         case 'settings':
  //           _navigateToScreen(const SettingsScreen());
  //           break;
  //       }
  //     },
  //     itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
  //       const PopupMenuItem<String>(
  //         value: 'profile',
  //         child: ListTile(leading: Icon(Icons.person), title: Text('Profil')),
  //       ),
  //       const PopupMenuItem<String>(
  //         value: 'settings',
  //         child: ListTile(
  //             leading: Icon(Icons.settings), title: Text('Paramètres')),
  //       ),
  //     ],
  //   );
  // }

  Widget _buildQuickStats(BuildContext context, Map<String, dynamic> stats) {
    final active = stats['active_employees']?.toString() ?? 'N/A';
    final pending = stats['pending_visits']?.toString() ?? 'N/A';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: AnimatedBuilder(
        animation: _animationController,
        builder: (context, _) {
          final t = _animationController.value;
          final greenA =
              Color.lerp(Colors.green.shade700, Colors.green.shade400, t)!;
          final greenB =
              Color.lerp(Colors.green.shade400, Colors.green.shade700, t)!;
          final redA = Color.lerp(Colors.red.shade700, Colors.red.shade400, t)!;
          final redB = Color.lerp(Colors.red.shade400, Colors.red.shade700, t)!;

          return LayoutBuilder(
            builder: (context, constraints) {
              // Target around 86px height per tile on phones for readability
              final gridWidth = constraints.maxWidth;
              final tileWidth = (gridWidth - 16) / 2; // crossAxisSpacing = 16
              final targetHeight = 86.0;
              final aspect = tileWidth / targetHeight;
              final aspectClamped = math.min(math.max(aspect, 1.2), 2.2);
              return GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: aspectClamped,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  _buildAnimatedStatTile(
                    icon: Icons.people,
                    value: active,
                    label: 'Employés Actifs',
                    colors: [greenA, greenB],
                  ),
                  _buildAnimatedStatTile(
                    icon: Icons.event,
                    value: pending,
                    label: 'Visites en Attente',
                    colors: [redA, redB],
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildAnimatedStatTile({
    required IconData icon,
    required String value,
    required String label,
    required List<Color> colors,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 22),
            const SizedBox(height: 4),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withOpacity(0.95),
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainActions(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.2,
        children: [
          DashboardCard(
              title: 'Gérer les employés',
              value: '',
              icon: Icons.people,
              color: Colors.blue,
              centered: true,
              onTap: () => _navigateToScreen(const EmployeeListScreen())),
          DashboardCard(
              title: 'Certificats Médicaux',
              value: '',
              icon: Icons.medical_information,
              color: Colors.green,
              centered: true,
              onTap: () =>
                  _navigateToScreen(const MedicalCertificatesScreen())),
          DashboardCard(
              title: 'Dossiers Médicaux',
              value: '',
              icon: Icons.folder,
              color: Colors.teal,
              centered: true,
              onTap: () => _navigateToScreen(const MedicalRecordsScreen())),
          DashboardCard(
              title: 'Accidents de travail',
              value: '',
              icon: Icons.personal_injury,
              color: Colors.orange,
              centered: true,
              onTap: () => _navigateToScreen(const WorkAccidentsScreen())),
          DashboardCard(
              title: 'Visites Obligatoires',
              value: '',
              icon: Icons.event_note,
              color: Colors.purple,
              centered: true,
              onTap: () => _showMandatoryVisitsMenu(context)),
        ],
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF2E7D32), Color(0xFF43A047)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Align(
              alignment: Alignment.bottomLeft,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Menu OSHapp',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Bonjour, ${widget.user.email}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.people_outline),
            title: const Text('Gérer les employés'),
            onTap: () {
              Navigator.pop(context);
              _navigateToScreen(const EmployeeListScreen());
            },
          ),
          ListTile(
            leading: const Icon(Icons.medical_information_outlined),
            title: const Text('Certificats Médicaux'),
            onTap: () {
              Navigator.pop(context);
              _navigateToScreen(const MedicalCertificatesScreen());
            },
          ),
          ListTile(
            leading: const Icon(Icons.folder_outlined),
            title: const Text('Dossiers Médicaux'),
            onTap: () {
              Navigator.pop(context);
              _navigateToScreen(const MedicalRecordsScreen());
            },
          ),
          ListTile(
            leading: const Icon(Icons.personal_injury_outlined),
            title: const Text('Accidents de travail'),
            onTap: () {
              Navigator.pop(context);
              _navigateToScreen(const WorkAccidentsScreen());
            },
          ),
          ListTile(
            leading: const Icon(Icons.event_note_outlined),
            title: const Text('Visites Obligatoires'),
            onTap: () {
              Navigator.pop(context);
              _showMandatoryVisitsMenu(context);
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Profil'),
            onTap: () {
              Navigator.pop(context);
              _navigateToScreen(ProfileScreen(user: widget.user));
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: const Text('Paramètres'),
            onTap: () {
              Navigator.pop(context);
              _navigateToScreen(const SettingsScreen());
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Déconnexion'),
            onTap: () {
              Navigator.pop(context);
              _logout();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(title, style: Theme.of(context).textTheme.titleLarge),
    );
  }

  Widget _buildAlertsSection(BuildContext context, List<Alert> alerts) {
    if (alerts.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(context, 'Alertes Importantes'),
          ...alerts.map((alert) => ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 0.0),
                leading: Icon(Icons.warning, color: Colors.red.shade700),
                title: Text(alert.title),
                subtitle: Text(alert.description),
                onTap: () => _navigateToLink(alert.link),
              )),
        ],
      ),
    );
  }

  Widget _buildRecentActivity(BuildContext context, List<Activity> activities) {
    if (activities.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16.0),
        child: Center(child: Text('Aucune activité récente.')),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(activities.length, (index) {
          final activity = activities[index];
          final details = _getActivityDetails(activity.type);
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4.0),
            child: InkWell(
              onTap: () => _navigateToLink(activity.link),
              child: ActivityCard(
                icon: details['icon'],
                title: activity.title,
                subtitle: activity.description,
                color: details['color'],
                iconColor: details['iconColor'],
              ),
            ),
          );
        }),
      ),
    );
  }

  Map<String, dynamic> _getActivityDetails(String type) {
    switch (type) {
      case 'NEW_EMPLOYEE':
        return {
          'icon': Icons.person_add,
          'color': Colors.green.shade50,
          'iconColor': Colors.green
        };
      case 'CERTIFICATE_SUBMITTED':
        return {
          'icon': Icons.document_scanner,
          'color': Colors.blue.shade50,
          'iconColor': Colors.blue
        };
      case 'VISIT_REQUEST':
        return {
          'icon': Icons.calendar_today,
          'color': Colors.orange.shade50,
          'iconColor': Colors.orange
        };
      default:
        return {
          'icon': Icons.info,
          'color': Colors.grey.shade50,
          'iconColor': Colors.grey
        };
    }
  }

  void _showMandatoryVisitsMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Wrap(
        children: [
          ListTile(
            leading: Icon(Icons.business_center_outlined,
                color: Theme.of(context).colorScheme.primary),
            title: const Text('Visites d\'embauche'),
            onTap: () {
              Navigator.pop(context);
              _navigateToScreen(const RequestMandatoryVisitsScreen(
                  title: 'Demander des Visites d\'Embauche',
                  visitType: 'PRE_EMPLOYMENT'));
            },
          ),
          ListTile(
            leading: Icon(Icons.medical_services_outlined,
                color: Theme.of(context).colorScheme.primary),
            title: const Text('Visites de reprise'),
            onTap: () {
              Navigator.pop(context);
              _navigateToScreen(const RequestMandatoryVisitsScreen(
                  title: 'Demander des Visites de Reprise',
                  visitType: 'RETURN_TO_WORK'));
            },
          ),
          ListTile(
            leading: Icon(Icons.event_repeat_outlined,
                color: Theme.of(context).colorScheme.primary),
            title: const Text('Visites périodiques'),
            onTap: () {
              Navigator.pop(context);
              _navigateToScreen(const RequestMandatoryVisitsScreen(
                  title: 'Demander des Visites Périodiques',
                  visitType: 'PERIODIC'));
            },
          ),
        ],
      ),
    );
  }

  void _navigateToScreen(Widget screen) {
    if (mounted) {
      Navigator.push(context, MaterialPageRoute(builder: (context) => screen));
    }
  }

  void _navigateToLink(String? link) {
    if (link == null || !mounted) return;

    final uri = Uri.parse(link);
    final resourceType =
        uri.pathSegments.isNotEmpty ? uri.pathSegments.first : null;

    switch (resourceType) {
      case 'employees':
        _navigateToScreen(const EmployeeListScreen());
        break;
      case 'medical-records':
        _navigateToScreen(const MedicalRecordsScreen());
        break;
      case 'medical-certificates':
        _navigateToScreen(const MedicalCertificatesScreen());
        break;
      case 'work-accidents':
        _navigateToScreen(const WorkAccidentsScreen());
        break;
      default:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lien non supporté: $link')),
        );
    }
  }
}
