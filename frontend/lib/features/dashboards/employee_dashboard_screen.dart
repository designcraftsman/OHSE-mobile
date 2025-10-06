import 'package:flutter/material.dart';
import 'package:collection/collection.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../shared/models/appointment.dart';
import '../../shared/models/employee.dart';
import '../../shared/models/notification.dart' as app_notification;
import '../../shared/models/user.dart';
import '../../shared/services/api_service.dart';
import '../../shared/services/auth_service.dart';
import '../../shared/widgets/error_display.dart';

import '../appointments/appointment_details_screen.dart';
import '../appointments/my_appointments_screen.dart';
import '../appointments/request_appointment_screen.dart';
import '../documents/documents_screen.dart';
import '../notifications/notification_screen.dart';
import '../profile/profile_screen.dart';

class EmployeeDashboardScreen extends StatefulWidget {
  final User user;

  const EmployeeDashboardScreen({super.key, required this.user});

  @override
  State<EmployeeDashboardScreen> createState() => _EmployeeDashboardScreenState();
}

class _EmployeeDashboardData {
  final List<Appointment> appointments;
  final List<Employee> subordinates;
  final List<app_notification.AppNotification> notifications;

  _EmployeeDashboardData({
    required this.appointments,
    required this.subordinates,
    required this.notifications,
  });
}

class _EmployeeDashboardScreenState extends State<EmployeeDashboardScreen> with TickerProviderStateMixin {
  void _logout() {
    Provider.of<AuthService>(context, listen: false).logout();
  }

  // Minimal greeting when employee profile is not yet available
  Widget _buildGreetingSliverMinimal(User user, List<app_notification.AppNotification> notifications) {
    final unreadCount = notifications.where((n) => !n.read).length;

    return SliverAppBar(
      leading: Builder(
        builder: (context) => IconButton(
          icon: const Icon(Icons.menu, color: Colors.white),
          onPressed: () => Scaffold.of(context).openDrawer(),
          tooltip: 'Menu',
        ),
      ),
      expandedHeight: 150.0,
      floating: false,
      pinned: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      actions: <Widget>[
        IconButton(icon: const Icon(Icons.logout), onPressed: _logout, tooltip: 'Déconnexion', color: Colors.white),
        Stack(alignment: Alignment.center, children: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => _navigateToNotifications(),
            color: Colors.white,
          ),
          if (unreadCount > 0)
            Positioned(
              top: 8, right: 8,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                child: Text('$unreadCount', style: const TextStyle(color: Colors.white, fontSize: 10), textAlign: TextAlign.center),
              ),
            ),
        ]),
        IconButton(
          icon: const Icon(Icons.account_circle_outlined),
          onPressed: () => _navigateTo(ProfileScreen(user: user)),
          tooltip: 'Mon Profil',
          color: Colors.white,
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            return Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [_color1Animation.value!, _color2Animation.value!],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: child,
            );
          },
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(left: 64.0, right: 16.0, top: 16.0, bottom: 16.0),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.bottomLeft,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: constraints.maxWidth),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.end,
                            spacing: 8.0,
                            runSpacing: 4.0,
                            children: [
                              Text(
                                'Bonjour,',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  shadows: [Shadow(blurRadius: 2, color: Colors.black.withValues(alpha: 0.3))],
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(bottom: 3.0),
                                child: Text(
                                  user.email,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w600,
                                    shadows: [Shadow(blurRadius: 2, color: Colors.black.withValues(alpha: 0.3))],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            DateFormat('EEEE, d MMMM yyyy', 'fr_FR').format(DateTime.now()),
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.9),
                              fontSize: 16,
                              shadows: [Shadow(blurRadius: 2, color: Colors.black.withValues(alpha: 0.3))],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<_EmployeeDashboardData>? _dashboardDataFuture;
  late AnimationController _animationController;
  late Animation<Color?> _color1Animation;
  late Animation<Color?> _color2Animation;
  late Animation<Color?> _bodyColor1Animation;
  late Animation<Color?> _bodyColor2Animation;

  @override
  void initState() {
    super.initState();
    _reloadData();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

    _color1Animation = ColorTween(
      begin: Colors.deepOrange.shade400,
      end: Colors.purple.shade400,
    ).animate(_animationController);

    _color2Animation = ColorTween(
      begin: Colors.red.shade600,
      end: Colors.deepPurple.shade700,
    ).animate(_animationController);

    _bodyColor1Animation = ColorTween(
      begin: Colors.grey.shade200,
      end: Colors.blue.shade100,
    ).animate(_animationController);

    _bodyColor2Animation = ColorTween(
      begin: Colors.blueGrey.shade50,
      end: Colors.purple.shade100,
    ).animate(_animationController);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _reloadData() {
    setState(() {
      _dashboardDataFuture = _loadData();
    });
  }

  Future<_EmployeeDashboardData> _loadData() async {
    final apiService = Provider.of<ApiService>(context, listen: false);
    List<Appointment> appointments = [];
    List<app_notification.AppNotification> notifications = [];
    List<Employee> subordinates = [];

    try {
      appointments = await apiService.getMyAppointments();
    } catch (e) {
      debugPrint('Failed to load appointments: $e');
    }

    try {
      notifications = await apiService.getNotifications();
    } catch (e) {
      debugPrint('Failed to load notifications: $e');
    }

    try {
      final isManager = await apiService.checkManagerStatus();
      if (isManager) {
        subordinates = await apiService.getSubordinates();
      }
    } catch (e) {
      debugPrint('Failed to load subordinates: $e');
    }

    return _EmployeeDashboardData(
      appointments: appointments,
      notifications: notifications,
      subordinates: subordinates,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: _buildDrawer(),
      body: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [_bodyColor1Animation.value!, _bodyColor2Animation.value!],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: child,
          );
        },
        child: FutureBuilder<_EmployeeDashboardData>(
          future: _dashboardDataFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return ErrorDisplay(message: snapshot.error.toString(), onRetry: _reloadData);
            }
            if (!snapshot.hasData) {
              return const Center(child: Text('Aucune donnée disponible.'));
            }

            final data = snapshot.data!;
            final employee = widget.user.employee; // May be null for new accounts
            final isManager = data.subordinates.isNotEmpty; // derive from loaded data

            return CustomScrollView(
              slivers: [
                if (employee != null)
                  _buildGreetingSliver(employee, data.notifications)
                else
                  _buildGreetingSliverMinimal(widget.user, data.notifications),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      const SizedBox(height: 16),
                      _buildUpcomingAppointmentCard(data.appointments),
                      const SizedBox(height: 24),
                      _buildQuickActionsGrid(),
                      const SizedBox(height: 24),
                      if (isManager && data.subordinates.isNotEmpty)
                        _buildTeamCarousel(data.subordinates),
                    ]),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  void _navigateTo(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => screen))
        .then((_) => _reloadData());
  }

  Widget _buildGreetingSliver(Employee employee, List<app_notification.AppNotification> notifications) {
    final unreadCount = notifications.where((n) => !n.read).length;

    return SliverAppBar(
      leading: Builder(
        builder: (context) => IconButton(
          icon: const Icon(Icons.menu, color: Colors.white),
          onPressed: () => Scaffold.of(context).openDrawer(),
          tooltip: 'Menu',
        ),
      ),
      expandedHeight: 150.0,
      floating: false,
      pinned: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      actions: <Widget>[
        IconButton(icon: const Icon(Icons.logout), onPressed: _logout, tooltip: 'Déconnexion', color: Colors.white),
        Stack(alignment: Alignment.center, children: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => _navigateToNotifications(),
            color: Colors.white,
          ),
          if (unreadCount > 0)
            Positioned(
              top: 8, right: 8,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                child: Text('$unreadCount', style: const TextStyle(color: Colors.white, fontSize: 10), textAlign: TextAlign.center),
              ),
            ),
        ]),
        IconButton(
          icon: const Icon(Icons.account_circle_outlined),
          onPressed: () => _navigateTo(ProfileScreen(user: widget.user)),
          tooltip: 'Mon Profil',
          color: Colors.white,
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            return Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [_color1Animation.value!, _color2Animation.value!],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: child, 
            );
          },
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(left: 64.0, right: 16.0, top: 16.0, bottom: 16.0),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.bottomLeft,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: constraints.maxWidth),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.end,
                            spacing: 8.0,
                            runSpacing: 4.0,
                            children: [
                              Text(
                                'Bonjour,',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  shadows: [Shadow(blurRadius: 2, color: Colors.black.withValues(alpha: 0.3))],
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(bottom: 3.0), // Align baseline
                                child: Text(
                                  widget.user.email,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w600,
                                    shadows: [Shadow(blurRadius: 2, color: Colors.black.withValues(alpha: 0.3))],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            DateFormat('EEEE, d MMMM yyyy', 'fr_FR').format(DateTime.now()),
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.9),
                              fontSize: 16,
                              shadows: [Shadow(blurRadius: 2, color: Colors.black.withValues(alpha: 0.3))],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUpcomingAppointmentCard(List<Appointment> appointments) {
    final upcoming = appointments
        .where((a) => a.statusUiCategory == 'CONFIRMED' && (a.appointmentDate?.isAfter(DateTime.now()) ?? false))
        .sortedBy((a) => a.appointmentDate!)
        .firstOrNull;

    if (upcoming == null) {
      return _buildInfoCard(
        icon: Icons.event_available_outlined,
        title: 'Aucun RDV à venir',
        subtitle: 'Vous êtes à jour.',
        gradient: LinearGradient(colors: [Colors.green.shade300, Colors.green.shade500]),
        onTap: () => _navigateTo(const RequestAppointmentScreen()),
      );
    }

    // Construction du sous-titre avec plus d'informations
    final dateStr = DateFormat('dd/MM/yyyy à HH:mm').format(upcoming.appointmentDate!);
    final visitMode = upcoming.visitModeDisplay;
    final medicalStaff = <String>[];
    
    if (upcoming.nurse != null) {
      final nurseName = '${upcoming.nurse!.employee?.firstName ?? ''} ${upcoming.nurse!.employee?.lastName ?? ''}'.trim();
      if (nurseName.isNotEmpty) medicalStaff.add('Inf: $nurseName');
    }
    
    if (upcoming.doctor != null) {
      final doctorName = '${upcoming.doctor!.employee?.firstName ?? ''} ${upcoming.doctor!.employee?.lastName ?? ''}'.trim();
      if (doctorName.isNotEmpty) medicalStaff.add('Dr: $doctorName');
    }
    
    String subtitle = 'Le $dateStr • $visitMode';
    if (medicalStaff.isNotEmpty) {
      subtitle += '\n${medicalStaff.join(' • ')}';
    }
    
    // Titre avec indicateur obligatoire si nécessaire
    String title = 'Prochain RDV: ${upcoming.typeDisplay}';
    if (upcoming.obligatory) {
      title += ' 🔴';
    }

    return _buildInfoCard(
      icon: Icons.event_outlined,
      title: title,
      subtitle: subtitle,
      gradient: LinearGradient(colors: [Colors.orange.shade400, Colors.red.shade400]),
      onTap: () => _navigateTo(AppointmentDetailsScreen(appointment: upcoming)),
    );
  }

  Widget _buildQuickActionsGrid() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Actions Rapides', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
      const SizedBox(height: 16),
      GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.2,
        children: [
          _buildActionTile(
              icon: Icons.calendar_today_outlined,
              label: 'Mes RDV',
              color: Colors.orange.shade400,
              onTap: () => _navigateTo(const MyAppointmentsScreen())),
          _buildActionTile(
              icon: Icons.description_outlined,
              label: 'Documents',
              color: Colors.green.shade400,
              onTap: () => _navigateTo(const DocumentsScreen())),
          _buildActionTile(
              icon: Icons.add_box_outlined,
              label: 'Demander un rendez-vous',
              color: Colors.blue.shade400,
              onTap: () => _navigateTo(const RequestAppointmentScreen())),
          _buildActionTile(
              icon: Icons.history_outlined,
              label: 'Historique',
              color: Colors.purple.shade400,
              onTap: () {}), // Placeholder for history
        ],
      ),
    ]);
  }

  Widget _buildTeamCarousel(List<Employee> subordinates) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Mon Équipe', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 12),
      SizedBox(
        height: 100,
        child: ListView.builder(
          scrollDirection: Axis.horizontal, itemCount: subordinates.length,
          itemBuilder: (context, index) {
            final sub = subordinates[index];
            return SizedBox(
              width: 80,
              child: Column(children: [
                CircleAvatar(radius: 30, child: Text(sub.initials)),
                const SizedBox(height: 8),
                Text(sub.fullName, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall),
              ]),
            );
          },
        ),
      ),
    ]);
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Gradient gradient,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 10,
              offset: const Offset(0, 5),
            )
          ],
        ),
        child: Row(children: [
          Icon(icon, color: Colors.white, size: 36),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(subtitle, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white70)),
            ]),
          ),
          const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 18),
        ]),
      ),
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
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(icon, size: 32, color: color),
              const SizedBox(height: 12),
              Flexible(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                  textAlign: TextAlign.center, // Center the text
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _navigateToNotifications() async {
    try {
      final notifications = await Provider.of<ApiService>(context, listen: false).getNotifications();
      if (mounted) {
        _navigateTo(NotificationScreen(initialNotifications: notifications));
      }
    } catch (e) {
      debugPrint('Failed to load notifications for navigation: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur au chargement des notifications: $e')),
        );
      }
    }
  }

  Widget _buildDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              return DrawerHeader(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [_color1Animation.value!, _color2Animation.value!],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: child,
              );
            },
            child: const Text('Menu', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
          ),
          _buildDrawerItem(Icons.home_outlined, 'Accueil', () => Navigator.pop(context)),
          _buildDrawerItem(Icons.calendar_today_outlined, 'Mes RDV', () {
            Navigator.pop(context);
            _navigateTo(const MyAppointmentsScreen());
          }),
          _buildDrawerItem(Icons.add_box_outlined, 'Demander un RDV', () {
            Navigator.pop(context);
            _navigateTo(const RequestAppointmentScreen());
          }),
          _buildDrawerItem(Icons.description_outlined, 'Documents', () {
            Navigator.pop(context);
            _navigateTo(const DocumentsScreen());
          }),
          _buildDrawerItem(Icons.notifications_outlined, 'Alertes', () {
            Navigator.pop(context);
            _navigateToNotifications();
          }),
          _buildDrawerItem(Icons.person_outline, 'Profil', () {
            Navigator.pop(context);
            _navigateTo(ProfileScreen(user: widget.user));
          }),
          const Divider(),
          _buildDrawerItem(Icons.logout, 'Déconnexion', _logout),
        ],
      ),
    );
  }

  ListTile _buildDrawerItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      onTap: onTap,
    );
  }
}
