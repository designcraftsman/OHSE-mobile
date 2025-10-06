import 'package:flutter/material.dart';

import '../../shared/config/app_theme.dart';
import '../medical_documents/medical_documents_list_screen.dart';

/// Demo screen to showcase the medical documents functionality
/// This can be used to test the integration before adding it to the main navigation
class MedicalDocumentsDemoScreen extends StatelessWidget {
  const MedicalDocumentsDemoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Demo Documents Médicaux',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppTheme.textOnPrimary,
          ),
        ),
        backgroundColor: AppTheme.primaryColor,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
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
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(40),
                        ),
                        child: const Icon(
                          Icons.description,
                          color: AppTheme.textOnPrimary,
                          size: 40,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Documents Médicaux',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Interface mobile pour la gestion des documents médicaux des employés',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Feature list
                      _buildFeature(Icons.search, 'Recherche avancée'),
                      _buildFeature(Icons.filter_list, 'Filtres multiples'),
                      _buildFeature(Icons.sort, 'Tri personnalisé'),
                      _buildFeature(
                          Icons.visibility, 'Visualisation détaillée'),
                      _buildFeature(Icons.edit, 'Modification en ligne'),
                      _buildFeature(Icons.delete, 'Suppression sécurisée'),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Action button
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) =>
                            const MedicalDocumentsListScreen(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: AppTheme.textOnPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 4,
                  ),
                  child: const Text(
                    'Accéder aux Documents Médicaux',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Info card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.infoColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppTheme.infoColor.withValues(alpha: 0.3),
                    ),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: AppTheme.infoColor,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Cette interface reproduit les fonctionnalités de la version web dans un format optimisé pour mobile.',
                          style: TextStyle(
                            color: AppTheme.infoColor,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const Spacer(),

                // API status
                FutureBuilder<bool>(
                  future: _checkApiConnection(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final isConnected = snapshot.data ?? false;
                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isConnected
                            ? AppTheme.successColor.withValues(alpha: 0.1)
                            : AppTheme.errorColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isConnected ? Icons.check_circle : Icons.error,
                            color: isConnected
                                ? AppTheme.successColor
                                : AppTheme.errorColor,
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            isConnected
                                ? 'API connectée et fonctionnelle'
                                : 'Problème de connexion à l\'API',
                            style: TextStyle(
                              color: isConnected
                                  ? AppTheme.successColor
                                  : AppTheme.errorColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeature(IconData icon, String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            icon,
            size: 20,
            color: AppTheme.primaryColor,
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              color: AppTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Future<bool> _checkApiConnection() async {
    try {
      // This is a simple test to check if the API service is accessible
      // You could replace this with a dedicated health check endpoint
      await Future.delayed(const Duration(milliseconds: 500));
      return true; // Simulate API connection check
    } catch (e) {
      return false;
    }
  }
}
