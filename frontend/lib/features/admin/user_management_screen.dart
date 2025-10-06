import 'package:flutter/material.dart';
import 'package:oshapp/shared/models/user.dart';
import 'package:oshapp/shared/services/api_service.dart';
import 'package:oshapp/shared/services/auth_service.dart';
import 'create_user_screen.dart';
import 'edit_user_screen.dart';
import 'package:provider/provider.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  UserManagementScreenState createState() => UserManagementScreenState();
}

class UserManagementScreenState extends State<UserManagementScreen> {
  List<User> _users = [];
  bool _isLoading = true;
  bool _canCreateUser = false;
  bool _canManageUsers = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
    });

    try {
      final apiService = Provider.of<ApiService>(context, listen: false);
      final authService = Provider.of<AuthService>(context, listen: false);
      // Fetch users
      final users = await apiService.getAllUsers();
      // Use current user's normalized roles for permissions
      final roles = authService.roles; // e.g., ['ADMIN', 'HR']

      if (mounted) {
        setState(() {
          _users = users;
          _canCreateUser = roles.contains('ADMIN') || roles.contains('HR');
          _canManageUsers = roles.contains('ADMIN');
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load data: $e')),
        );
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _refreshUsers() {
    _loadData();
  }

    void _navigateToCreateUserScreen() async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const CreateUserScreen()),
    );

    if (result == true) {
      _refreshUsers();
    }
  }

  void _navigateToEditUserScreen(User user) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => EditUserScreen(user: user)),
    );

    if (result == true) {
      _refreshUsers();
    }
  }

  void _showDeleteConfirmationDialog(User user) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirmer la suppression'),
          content: Text(
              'Êtes-vous sûr de vouloir supprimer l\'utilisateur ${user.email} ? Cette action est irréversible.'),
          actions: <Widget>[
            TextButton(
              child: const Text('Annuler'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Supprimer'),
              onPressed: () {
                Navigator.of(context).pop(); // Ferme le dialogue
                             //if (user.id != null) {
                  //_deleteUser(int.parse(user.id));
               // } // Supprime l'utilisateur  
                                _deleteUser(user.id); // Supprime l'utilisateur
              },
            ),
          ],
        );
      },
    );
  }
//  void _deleteUser(int userId) async {
    void _deleteUser(String userId) async {
    try {
      final apiService = Provider.of<ApiService>(context, listen: false);
            await apiService.deleteUser(int.parse(userId));
                  // await apiService.deleteUser(userId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Utilisateur supprimé avec succès'),
            backgroundColor: Colors.green,
          ),
        );
        _refreshUsers(); // Rafraîchir la liste
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors de la suppression : $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des Utilisateurs'),
        actions: [
          if (_canCreateUser)
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: _navigateToCreateUserScreen,
              tooltip: 'Ajouter un utilisateur',
            ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshUsers,
            tooltip: 'Rafraîchir',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: _users.isEmpty
                  ? const Center(child: Text('Aucun utilisateur trouvé.'))
                  : ListView.builder(
                      itemCount: _users.length,
                      itemBuilder: (context, index) {
                        final user = _users[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  //                  title: Text(user.email ?? 'No email provided'),
                  title: Text(user.email),
                  subtitle: Text('Rôles : ${user.roles.join(', ')}'),
                  trailing: _canManageUsers
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => _navigateToEditUserScreen(user),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () =>
                                  _showDeleteConfirmationDialog(user),
                            ),
                          ],
                        )
                      : null,
                ),
              );
            }, // end of itemBuilder
          ), // end of ListView.builder
        ), // end of RefreshIndicator
    );
  }
}
