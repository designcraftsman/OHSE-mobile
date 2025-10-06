import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:oshapp/shared/services/api_service.dart';
import 'package:oshapp/shared/models/appointment.dart';
import 'package:oshapp/features/appointments/appointment_details_screen.dart';
import 'package:oshapp/shared/widgets/appointment_proposal_dialog.dart';

class AppointmentActionHandlerScreen extends StatefulWidget {
  final int appointmentId;
  final String? action; // view | confirm | propose | cancel

  const AppointmentActionHandlerScreen({super.key, required this.appointmentId, this.action});

  @override
  State<AppointmentActionHandlerScreen> createState() => _AppointmentActionHandlerScreenState();
}

class _AppointmentActionHandlerScreenState extends State<AppointmentActionHandlerScreen> {
  bool _started = false;
  late ApiService _api;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _api = Provider.of<ApiService>(context, listen: false);
    if (!_started) {
      _started = true;
      // Defer to next frame to ensure context is fully ready
      WidgetsBinding.instance.addPostFrameCallback((_) => _process());
    }
  }

  Future<void> _process() async {
    final action = (widget.action ?? 'view').toLowerCase();
    try {
      if (action == 'confirm') {
        await _api.confirmAppointment(widget.appointmentId);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Rendez-vous confirmé.'), backgroundColor: Colors.green),
        );
        // Navigate to details after confirm
        await _openDetails();
        return;
      }

      if (action == 'cancel') {
        final reason = await _askCancelReason();
        if (!mounted) return;
        await _api.cancelAppointment(widget.appointmentId, reason: (reason == null || reason.isEmpty) ? null : reason);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Rendez-vous annulé.'), backgroundColor: Colors.green),
        );
        Navigator.of(context).maybePop();
        return;
      }

      // For view/propose we need appointment details
      final appointment = await _api.getAppointmentById(widget.appointmentId);

      if (!mounted) return;
      if (action == 'propose') {
        final result = await showDialog<Map<String, dynamic>>(
          context: context,
          builder: (BuildContext context) => AppointmentProposalDialog(appointment: appointment),
        );
        if (!mounted) return;
        if (result != null) {
          await _api.proposeAppointmentSlot(
            appointmentId: appointment.id,
            proposedDate: result['proposedDate'],
            comments: result['reason'],
            visitMode: result['visitMode'],
          );
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Proposition envoyée.'), backgroundColor: Colors.green),
          );
        }
      }

      // Default: open details
      await _openDetails(appointment: appointment);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e'), backgroundColor: Theme.of(context).colorScheme.error),
      );
      Navigator.of(context).maybePop();
    }
  }

  Future<void> _openDetails({Appointment? appointment}) async {
    final appt = appointment ?? await _api.getAppointmentById(widget.appointmentId);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => AppointmentDetailsScreen(appointment: appt)),
    );
  }

  Future<String?> _askCancelReason() async {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Motif d\'annulation'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(hintText: 'Saisissez la raison (optionnel)'),
            maxLines: 3,
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Fermer')),
            ElevatedButton(onPressed: () => Navigator.of(context).pop(controller.text.trim()), child: const Text('Valider')),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Simple placeholder while processing
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
