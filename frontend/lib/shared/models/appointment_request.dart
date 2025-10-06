class AppointmentRequest {
  final int employeeId;
  final String? motif;
  final String? notes;
  final String requestedDateEmployee;
  final String visitMode;

  AppointmentRequest({
    required this.employeeId,
    this.motif,
    this.notes,
    required this.requestedDateEmployee,
    required this.visitMode,
  });

  Map<String, dynamic> toJson() {
    return {
      'motif': motif,
      'notes': notes,
      'requestedDateEmployee': requestedDateEmployee,
      'visitMode': visitMode,
      'employeeId': employeeId,
    }..removeWhere((key, value) => value == null);
  }
}
