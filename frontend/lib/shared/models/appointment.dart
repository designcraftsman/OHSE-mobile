import 'package:flutter/material.dart';
import 'package:oshapp/shared/models/user.dart';

// Represents the detailed Appointment object received from the backend (AppointmentResponseDTO)
class Appointment {
  final int id;
  final int employeeId;
  final String employeeName;
  final String employeeEmail;
  final String? cancellationReason;
  final User? nurse;
  final User? doctor;
  final String type;
  final String status;
  final String? visitMode;
  final DateTime? requestedDateEmployee;
  final DateTime? proposedDate;
  final DateTime? appointmentDate;
  final String? motif;
  final String? reason;
  final String? notes;
  final String? location;
  final bool obligatory;
  final User? createdBy;
  final DateTime createdAt;
  final DateTime? updatedAt;

  // OSHapp Workflow Fields
  final String? priority;
  final List<String>? preferredTimeSlots;
  final bool? flexibleSchedule;
  final List<String>? notificationChannels;
  final String? workflowStep;
  final String? comments;

  Appointment({
    required this.id,
    required this.employeeId,
    required this.employeeName,
    required this.employeeEmail,
    this.cancellationReason,
    this.nurse,
    this.doctor,
    required this.type,
    required this.status,
    this.visitMode,
    required this.requestedDateEmployee,
    this.proposedDate,
    this.appointmentDate,
    required this.motif,
    required this.reason,
    required this.notes,
    required this.location,
    required this.obligatory,
    this.createdBy,
    required this.createdAt,
    this.updatedAt,
    this.priority,
    this.preferredTimeSlots,
    this.flexibleSchedule,
    this.notificationChannels,
    this.workflowStep,
    this.comments,
  });

  factory Appointment.fromJson(Map<String, dynamic> json) {
    int? safeParseInt(dynamic value) {
      if (value == null) return null;
      if (value is int) return value;
      if (value is String) return int.tryParse(value);
      return null;
    }

    DateTime? safeParseDateTime(dynamic value) {
      if (value is String) return DateTime.tryParse(value);
      return null;
    }

    final appointmentId = safeParseInt(json['id']);
    final employeeIdValue = safeParseInt(json['employeeId']);

    if (appointmentId == null) {
      throw ArgumentError(
          'Appointment ID is missing or invalid: ${json['id']}');
    }
    if (employeeIdValue == null) {
      throw ArgumentError(
          'Employee ID is missing or invalid for appointment: ${json['id']}');
    }

    return Appointment(
      id: appointmentId,
      employeeId: employeeIdValue,
      employeeName: json['employeeName'] ?? 'N/A',
      employeeEmail: json['employeeEmail'] ?? 'N/A',
      cancellationReason:
          json['cancellationReason'] ?? 'Aucune raison d\'annulation',
      nurse: json['nurse'] != null ? User.fromJson(json['nurse']) : null,
      doctor: json['doctor'] != null ? User.fromJson(json['doctor']) : null,
      type: (json['type'] is List
              ? (json['type'] as List).join(', ')
              : json['type']) ??
          'UNKNOWN',
      status: (json['status'] is List
              ? (json['status'] as List).join(', ')
              : json['status']) ??
          'UNKNOWN',
      visitMode: json['visitMode']?.toString(),
      requestedDateEmployee: safeParseDateTime(json['requestedDateEmployee']),
      proposedDate: safeParseDateTime(json['proposedDate']),
      appointmentDate: safeParseDateTime(json['appointmentDate']),
      motif: json['motif'] is List
          ? (json['motif'] as List).join(', ')
          : json['motif'],
      reason: json['reason'] is List
          ? (json['reason'] as List).join(', ')
          : json['reason'],
      notes: json['notes'] is List
          ? (json['notes'] as List).join(', ')
          : json['notes'],
      location: json['location'] is List
          ? (json['location'] as List).join(', ')
          : json['location'],
      obligatory: json['obligatory'] ?? false,
      createdBy:
          json['createdBy'] != null ? User.fromJson(json['createdBy']) : null,
      createdAt: safeParseDateTime(json['createdAt']) ?? DateTime.now(),
      updatedAt: safeParseDateTime(json['updatedAt']),
      priority: json['priority'] is List
          ? (json['priority'] as List).join(', ')
          : json['priority'],
      preferredTimeSlots: json['preferredTimeSlots'] != null
          ? List<String>.from(json['preferredTimeSlots'])
          : null,
      flexibleSchedule: json['flexibleSchedule'],
      notificationChannels: json['notificationChannels'] != null
          ? List<String>.from(json['notificationChannels'])
          : null,
      workflowStep: json['workflowStep'] is List
          ? (json['workflowStep'] as List).join(', ')
          : json['workflowStep'],
      comments: json['comments'] is List
          ? (json['comments'] as List).join(', ')
          : json['comments'],
    );
  }

  // Getter for backward compatibility
  String get appointmentType => type;

  // Normalize backend status for robust comparisons
  String get _statusNorm => status.toUpperCase().trim();

  String get statusDisplay {
    final s = _statusNorm;
    switch (s) {
      case 'REQUESTED_EMPLOYEE':
      case 'REQUESTED':
        return 'En attente de la réponse de medecin ou infirmier';
      case 'PROPOSED_MEDICIN':
      case 'PROPOSED_MEDECIN':
      case 'PROPOSED_BY_DOCTOR':
      case 'PROPOSED_BY_NURSE':
      case 'PROPOSED_BY_MEDICAL_STAFF':
      case 'PROPOSED_MEDICAL':
      case 'PROPOSED':
        return 'Proposé par medecin ou infirmier';
      case 'CONFIRMED':
        return 'Confirmé';
      case 'CANCELLED':
      case 'CANCELED':
        return 'Annulé';
      case 'COMPLETED':
        return 'Terminé';
      case 'OBLIGATORY':
        return 'Planifié (Obligatoire)';
      default:
        return status; // Affiche le statut brut si non mappé
    }
  }

  String get typeDisplay {
    switch (type) {
      case 'SPONTANEOUS':
        return 'Visite Spontanée';
      case 'OBLIGATORY':
        return 'Visite Obligatoire';
      case 'RETURN_TO_WORK':
        return 'Visite de Reprise';
      case 'PRE_EMPLOYMENT':
        return 'Visite d\'Embauche';
      case 'PERIODIC':
        return 'Visite Périodique';
      default:
        return type; // Affiche le type brut si non mappé
    }
  }

  String get visitModeDisplay {
    switch (visitMode) {
      case 'IN_PERSON':
        return 'Présentiel';
      case 'REMOTE':
        return 'À distance';
      case null:
        return 'Non spécifié';
      default:
        return visitMode!; // Affiche la valeur brute si non mappée
    }
  }

  /// Minimal UI category for status to simplify filtering and display
  String get statusUiCategory {
    final s = _statusNorm;
    switch (s) {
      case 'REQUESTED_EMPLOYEE':
      case 'REQUESTED':
        return 'REQUESTED';
      case 'PROPOSED_MEDICIN':
      case 'PROPOSED_MEDECIN':
      case 'PROPOSED_BY_DOCTOR':
      case 'PROPOSED_BY_NURSE':
      case 'PROPOSED_BY_MEDICAL_STAFF':
      case 'PROPOSED_MEDICAL':
      case 'PROPOSED':
        return 'PROPOSED';
      case 'CONFIRMED':
      case 'OBLIGATORY':
        return 'CONFIRMED';
      case 'CANCELLED':
      case 'CANCELED':
        return 'CANCELLED';
      case 'COMPLETED':
        return 'COMPLETED';
      default:
        return s;
    }
  }

  /// Localized display for the minimal UI category
  String get statusUiDisplay {
    switch (statusUiCategory) {
      case 'REQUESTED':
        return 'En attente';
      case 'PROPOSED':
        return 'Proposé par médical';
      case 'CONFIRMED':
        return 'Confirmé';
      case 'CANCELLED':
        return 'Annulé';
      case 'COMPLETED':
        return 'Terminé';
      default:
        return statusDisplay;
    }
  }

  Color get statusColor {
    switch (statusUiCategory) {
      case 'REQUESTED':
        return Colors.orange;
      case 'PROPOSED':
        return Colors.blueAccent;
      case 'CONFIRMED':
        return Colors.green;
      case 'CANCELLED':
        return Colors.red;
      case 'COMPLETED':
        return Colors.purple;
      default:
        return Colors.black;
    }
  }

  // Getters for backward compatibility with existing code
  String get employee => employeeName;
  String? get employeeManager1 => null; // TODO: Add manager info from backend
  String? get employeeManager2 => null; // TODO: Add manager info from backend
}

// // Represents the object sent to the backend to create/update appointments (AppointmentRequestDTO)
// class AppointmentRequest {
//   final int? employeeId;
//   final List<int>? employeeIds;
//   final String type;
//   final DateTime? requestedDate;
//   final DateTime? proposedDate;
//   final DateTime? appointmentDate;
//   final String? reason;
//   final String? comments;
//   final String? location;
//   final bool? isObligatory;

//   // OSHapp Workflow Fields
//   final String? priority;
//   final List<String>? preferredTimeSlots;
//   final bool? flexibleSchedule;
//   final List<String>? notificationChannels;
//   final String? workflowStep;

//   AppointmentRequest({
//     this.employeeId,
//     this.employeeIds,
//     required this.type,
//     this.requestedDate,
//     this.proposedDate,
//     this.appointmentDate,
//     this.reason,
//     this.comments,
//     this.location,
//     this.isObligatory,
//     this.priority,
//     this.preferredTimeSlots,
//     this.flexibleSchedule,
//     this.notificationChannels,
//     this.workflowStep,
//   });

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = {'type': type};
//     if (employeeId != null) data['employeeId'] = employeeId;
//     if (employeeIds != null) data['employeeIds'] = employeeIds;
//     if (requestedDate != null) data['requestedDate'] = requestedDate!.toIso8601String();
//     if (proposedDate != null) data['proposedDate'] = proposedDate!.toIso8601String();
//     if (appointmentDate != null) data['appointmentDate'] = appointmentDate!.toIso8601String();
//     if (reason != null) data['reason'] = reason;
//     if (comments != null) data['comments'] = comments;
//     if (location != null) data['location'] = location;
//     if (isObligatory != null) data['isObligatory'] = isObligatory;
//     if (priority != null) data['priority'] = priority;
//     if (preferredTimeSlots != null) data['preferredTimeSlots'] = preferredTimeSlots;
//     if (flexibleSchedule != null) data['flexibleSchedule'] = flexibleSchedule;
//     if (notificationChannels != null) data['notificationChannels'] = notificationChannels;
//     if (workflowStep != null) data['workflowStep'] = workflowStep;
//     return data;
//   }
// }
