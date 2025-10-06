import 'package:flutter/material.dart';

class MedicalFitnessScreen extends StatefulWidget {
  const MedicalFitnessScreen({super.key});

  @override
  State<MedicalFitnessScreen> createState() => _MedicalFitnessScreenState();
}

class _MedicalFitnessScreenState extends State<MedicalFitnessScreen> {
  Map<String, dynamic>? _fitnessData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFitnessData();
  }

  Future<void> _loadFitnessData() async {
    setState(() {
      _isLoading = true;
    });

    // Simulation du chargement des données
    await Future.delayed(const Duration(seconds: 1));

    if (mounted) {
      setState(() {
        _fitnessData = {
          'status': 'APTITUDE_TOTALE',
          'validUntil': '2024-12-31',
          'restrictions': [],
          'recommendations': [
            'Port de lunettes de sécurité obligatoire',
            'Éviter les postures prolongées',
          ],
          'lastVisit': '2024-01-15',
          'nextVisit': '2024-07-15',
          'doctor': 'Dr. Fatima Zahra',
          'notes': 'Aptitude totale sans restriction. Recommandations de prévention respectées.',
        };
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Aptitude Médicale'),
        backgroundColor: const Color(0xFFD32F2F),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFFD32F2F),
              ),
            )
          : _fitnessData == null
              ? _buildErrorWidget()
              : _buildFitnessContent(),
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            size: 64,
            color: Color(0xFFD32F2F),
          ),
          const SizedBox(height: 16),
          const Text(
            'Impossible de charger les données d\'aptitude',
            style: TextStyle(
              fontSize: 16,
              color: Color(0xFFD32F2F),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loadFitnessData,
            child: const Text('Réessayer'),
          ),
        ],
      ),
    );
  }

  Widget _buildFitnessContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStatusCard(),
          const SizedBox(height: 16),
          _buildDetailsCard(),
          const SizedBox(height: 16),
          _buildRecommendationsCard(),
          const SizedBox(height: 16),
          _buildTimelineCard(),
        ],
      ),
    );
  }

  Widget _buildStatusCard() {
    final status = _fitnessData!['status'];
    final statusColor = _getStatusColor(status);
    final statusText = _getStatusText(status);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(40),
            ),
            child: Icon(
              _getStatusIcon(status),
              color: statusColor,
              size: 40,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            statusText,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: statusColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Valide jusqu\'au ${_formatDate(_fitnessData!['validUntil'])}',
            style: const TextStyle(
              fontSize: 16,
              color: Color(0xFF666666),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Détails de l\'Aptitude',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF333333),
            ),
          ),
          const SizedBox(height: 16),
          _buildDetailRow('Médecin', _fitnessData!['doctor']),
          _buildDetailRow('Dernière visite', _formatDate(_fitnessData!['lastVisit'])),
          _buildDetailRow('Prochaine visite', _formatDate(_fitnessData!['nextVisit'])),
          const SizedBox(height: 16),
          const Text(
            'Notes médicales',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Color(0xFF333333),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _fitnessData!['notes'],
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF666666),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendationsCard() {
    final recommendations = _fitnessData!['recommendations'] as List<String>;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Recommandations',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF333333),
            ),
          ),
          const SizedBox(height: 16),
          if (recommendations.isEmpty)
            const Text(
              'Aucune recommandation particulière',
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF666666),
                fontStyle: FontStyle.italic,
              ),
            )
          else
            ...recommendations.map((rec) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.check_circle,
                    color: Color(0xFF4CAF50),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      rec,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF666666),
                      ),
                    ),
                  ),
                ],
              ),
            )),
        ],
      ),
    );
  }

  Widget _buildTimelineCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Historique des Visites',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF333333),
            ),
          ),
          const SizedBox(height: 16),
          _buildTimelineItem(
            'Visite médicale',
            '15 janvier 2024',
            'Aptitude totale renouvelée',
            Icons.medical_services,
            Colors.green,
          ),
          _buildTimelineItem(
            'Visite de contrôle',
            '15 juillet 2023',
            'Aptitude confirmée',
            Icons.check_circle,
            Colors.blue,
          ),
          _buildTimelineItem(
            'Visite d\'embauche',
            '15 janvier 2023',
            'Première aptitude délivrée',
            Icons.person_add,
            Colors.orange,
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color(0xFF666666),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF333333),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineItem(String title, String date, String description, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF333333),
                  ),
                ),
                Text(
                  date,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF666666),
                  ),
                ),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF999999),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'APTITUDE_TOTALE':
        return Colors.green;
      case 'APTITUDE_AVEC_RESTRICTIONS':
        return Colors.orange;
      case 'INAPTITUDE_TOTALE':
        return Colors.red;
      case 'INAPTITUDE_TEMPORAIRE':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'APTITUDE_TOTALE':
        return 'Aptitude Totale';
      case 'APTITUDE_AVEC_RESTRICTIONS':
        return 'Aptitude avec Restrictions';
      case 'INAPTITUDE_TOTALE':
        return 'Inaptitude Totale';
      case 'INAPTITUDE_TEMPORAIRE':
        return 'Inaptitude Temporaire';
      default:
        return 'Statut inconnu';
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'APTITUDE_TOTALE':
        return Icons.check_circle;
      case 'APTITUDE_AVEC_RESTRICTIONS':
        return Icons.warning;
      case 'INAPTITUDE_TOTALE':
        return Icons.cancel;
      case 'INAPTITUDE_TEMPORAIRE':
        return Icons.pause_circle;
      default:
        return Icons.help;
    }
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    } catch (e) {
      return dateString;
    }
  }
} 