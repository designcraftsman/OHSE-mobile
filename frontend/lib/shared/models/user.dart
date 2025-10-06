import 'package:flutter/foundation.dart';
import 'package:oshapp/shared/models/employee.dart';

@immutable
class User {
  final String id;
  final String username;
  final String email;
  final List<String> roles;
  final bool isActive;
  final bool enabled;
  final Employee? employee;
  final User? n1;
  final User? n2;

  const User({
    required this.id,
    required this.username,
    required this.email,
    required this.roles,
    required this.isActive,
    required this.enabled,
    this.employee,
    this.n1,
    this.n2,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    // Handles both nested (from login) and direct user data structures.
    final userData = json['user'] ?? json;

    // Parse roles from the determined user data.
    final rolesData = userData['roles'];
    List<String> roles = [];
    if (rolesData != null && rolesData is List) {
      roles = List<String>.from(rolesData.map((r) => r.toString()));
    }

    return User(
      id: userData['id']?.toString() ?? '',
      username: userData['username']?.toString() ?? '',
      email: userData['email']?.toString() ?? '',
      roles: roles,
      isActive: userData['active'] ?? false,
      enabled: userData['enabled'] ?? false,
      employee: userData['employee'] != null
          ? Employee.fromJson(userData['employee'])
          : null,
      n1: userData['n1'] != null ? User.fromJson(userData['n1']) : null,
      n2: userData['n2'] != null ? User.fromJson(userData['n2']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'roles': roles,
      'active': isActive,
      'enabled': enabled,
      'employee': employee?.toJson(),
      'n1': n1?.toJson(),
      'n2': n2?.toJson(),
    };
  }

  static String _normalizeRoleName(String role) {
    var name = role.trim().toUpperCase();
    if (name.startsWith('ROLE_')) {
      name = name.substring(5);
    }
    if (name == 'RH') name = 'HR';
    if (name == 'INFIRMIER') name = 'NURSE';
    if (name == 'MEDECIN') name = 'DOCTOR';
    return name;
  }

  bool hasRole(String role) {
    final target = _normalizeRoleName(role);
    return roles.any((r) => _normalizeRoleName(r) == target);
  }

  factory User.empty() {
    return const User(
      id: '',
      username: '',
      email: '',
      roles: [],
      isActive: false,
      enabled: false,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is User && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
