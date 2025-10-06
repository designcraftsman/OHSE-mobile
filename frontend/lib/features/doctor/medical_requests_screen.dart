import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:oshapp/shared/models/appointment.dart';
import 'package:oshapp/shared/services/api_service.dart';
import 'package:oshapp/shared/widgets/appointment_proposal_dialog.dart';
import 'package:provider/provider.dart';

class MedicalRequestsScreen extends StatefulWidget {
  const MedicalRequestsScreen({super.key});

  @override
  State<MedicalRequestsScreen> createState() => _MedicalRequestsScreenState();
}

class _MedicalRequestsScreenState extends State<MedicalRequestsScreen> {
  late final ApiService _apiService;
  List<Appointment> _requests = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    // ApiService is fetched here and not in _loadRequests to ensure it's available
    // for other methods like _submitProposal without needing to pass it around.
    _apiService = Provider.of<ApiService>(context, listen: false);
    _loadRequests();
  }

  Future<void> _loadRequests() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final response = await _apiService.getAppointments({'status': 'REQUESTED'});
      if (mounted) {
        setState(() {
          _requests = response['appointments'] as List<Appointment>;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _proposeSlot(Appointment request) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => AppointmentProposalDialog(appointment: request),
    );
    if (!mounted) return;
    if (result != null) {
      await _submitProposal(
        request.id,
        result['proposedDate'] as DateTime,
        (result['reason'] as String?) ?? '',
        result['visitMode'] as String?,
      );
    }
  }

  Future<void> _submitProposal(int appointmentId, DateTime date, String motif, String? visitMode) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );
    try {
      await _apiService.proposeAppointmentSlot(
        appointmentId: appointmentId,
        proposedDate: date,
        comments: motif,
        visitMode: visitMode,
      );
      if (!mounted) return;
      Navigator.of(context).pop(); // Close loading indicator
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Proposition envoyée avec succès.')),
        );
        _loadRequests(); // Refresh list
      }
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop(); // Close loading indicator
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors de la proposition: $e')),
        );
      }
    }
  }

  void _showDetails(Appointment req) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Détails de la demande'),
        content: SingleChildScrollView(
          child: ListBody(
            children: <Widget>[
              Text('Employé: ${req.employeeName}'),
              const SizedBox(height: 8),
              Text('Date demandée: ${DateFormat('dd/MM/yyyy HH:mm').format(req.requestedDateEmployee!)}'),
              const SizedBox(height: 8),
              Text('Type: ${req.type}'),
              const SizedBox(height: 8),
              Text('Motif initial: ${req.reason ?? 'Non spécifié'}'),
              const SizedBox(height: 8),
              Text('Statut: ${req.statusUiDisplay}', style: TextStyle(color: req.statusColor, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  void _handleAction(String action, Appointment req) {
    if (action == 'proposer') {
      _proposeSlot(req);
    } else if (action == 'voir') {
      _showDetails(req);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Demandes de Rendez-vous'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadRequests,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Erreur: $_error'),
                    const SizedBox(height: 8),
                    ElevatedButton(onPressed: _loadRequests, child: const Text('Réessayer')),
                  ],
                ))
              : _requests.isEmpty
                  ? const Center(child: Text('Aucune demande en attente.'))
                  : RefreshIndicator(
                      onRefresh: _loadRequests,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(8),
                        itemCount: _requests.length,
                        itemBuilder: (context, index) {
                          final req = _requests[index];
                          return Card(
                            elevation: 3,
                            margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                            child: ListTile(
                              leading: CircleAvatar(backgroundColor: req.statusColor, child: const Icon(Icons.medical_services, color: Colors.white)),
                              title: Text(req.employeeName, style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text('Demandé pour le ${DateFormat('dd/MM/yyyy').format(req.requestedDateEmployee!)}\nMotif: ${req.reason ?? 'N/A'}'),
                              isThreeLine: true,
                              trailing: PopupMenuButton<String>(
                                onSelected: (value) => _handleAction(value, req),
                                itemBuilder: (context) => [
                                  const PopupMenuItem(value: 'proposer', child: Text('Proposer créneau')),
                                  const PopupMenuItem(value: 'voir', child: Text('Voir détails')),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    )
      );
  }
}