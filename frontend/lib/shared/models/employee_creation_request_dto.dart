import 'package:flutter/foundation.dart';

@immutable
class EmployeeCreationRequestDTO {
  final String? id; // Use String for ID consistency in frontend
  final String? userId;
  final String firstName;
  final String lastName;
  final String email;
  final String? password;
  final String? jobTitle;
  final String? department;
  final String? phoneNumber;
  final String? address;
  final List<int>? roleIds;
  final String? managerId;

  const EmployeeCreationRequestDTO({
    this.id,
    this.userId,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.password,
    this.jobTitle,
    this.department,
    this.phoneNumber,
    this.address,
    this.roleIds,
    this.managerId,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'password': password,
      // The Java DTO uses 'position', let's match that.
      'position': jobTitle,
      'department': department,
      'phoneNumber': phoneNumber,
      'address': address,
      'roleIds': roleIds,
      // The Java DTO uses manager1Id, let's assume it maps from managerId
      'manager1Id': managerId,
    }..removeWhere((key, value) => value == null);
  }
}
