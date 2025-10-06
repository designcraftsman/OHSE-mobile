import 'package:flutter/material.dart';
import 'package:oshapp/shared/models/medical_certificate.dart';
import 'package:oshapp/shared/services/api_service.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class MedicalCertificatesScreen extends StatefulWidget {
  const MedicalCertificatesScreen({super.key});

  @override
  MedicalCertificatesScreenState createState() => MedicalCertificatesScreenState();
}

class MedicalCertificatesScreenState extends State<MedicalCertificatesScreen> {
  List<MedicalCertificate> _certificates = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCertificates();
  }

  Future<void> _loadCertificates() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final apiService = Provider.of<ApiService>(context, listen: false);
      final certificates = await apiService.getMedicalCertificates();
      if (mounted) {
        setState(() {
          _certificates = certificates;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load certificates: $e')),
        );
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Certificats Médicaux'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadCertificates,
              child: _certificates.isEmpty
                  ? const Center(
                      child: Text('Aucun certificat médical trouvé.'),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(8.0),
                      itemCount: _certificates.length,
                      itemBuilder: (context, index) {
                        final cert = _certificates[index];
              return Card(
                elevation: 2,
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _getStatusColor(cert.status, theme),
                    child: const Icon(Icons.description_outlined, color: Colors.white),
                  ),
                  title: Text(cert.employeeName, style: theme.textTheme.titleMedium),
                  subtitle: Text('Du ${DateFormat('dd/MM/yyyy').format(cert.startDate)} au ${DateFormat('dd/MM/yyyy').format(cert.endDate)}\nMotif: ${cert.reason}'),
                  trailing: Text(cert.status, style: TextStyle(color: _getStatusColor(cert.status, theme), fontWeight: FontWeight.bold)),
                  isThreeLine: true,
                ),
              );
            },
          ),
      ),
    );
  }

  Color _getStatusColor(String status, ThemeData theme) {
    switch (status.toUpperCase()) {
      case 'APPROVED':
        return Colors.green;
      case 'PENDING':
        return Colors.orange;
      case 'REJECTED':
        return theme.colorScheme.error;
      default:
        return Colors.grey;
    }
  }
}
