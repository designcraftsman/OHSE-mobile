import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:oshapp/shared/models/employee_creation_request_dto.dart'
    show EmployeeCreationRequestDTO;

import '../models/appointment.dart';
import 'package:dio/dio.dart';
import 'package:oshapp/shared/config/app_config.dart';
import 'package:oshapp/shared/errors/api_exception.dart';
import 'package:oshapp/shared/services/logger_service.dart';
import 'package:oshapp/shared/models/user.dart';
import 'package:oshapp/shared/models/role.dart';
import 'package:oshapp/shared/models/company.dart';
import 'package:oshapp/shared/models/notification.dart';
import 'package:oshapp/shared/models/employee.dart';
import 'package:oshapp/shared/models/alert.dart';
import 'package:oshapp/shared/models/activity.dart';
import 'package:oshapp/shared/models/admin_dashboard_data.dart';
import 'package:oshapp/shared/models/doctor_dashboard_data.dart';
import 'package:oshapp/shared/models/nurse_dashboard_data.dart';
import 'package:oshapp/shared/models/hse_dashboard_data.dart';
import 'package:oshapp/shared/models/medical_certificate.dart';
import 'package:oshapp/shared/models/work_accident.dart';
import 'package:oshapp/shared/models/appointment_request.dart';
import 'package:oshapp/shared/models/medical_document.dart';

class ApiService {
  final Dio _dio = Dio();
  // The token is now managed by AuthService to ensure a single source of truth.
  // The interceptor will dynamically fetch the token from AuthService when needed,
  // or AuthService will set it directly using a new method.

  ApiService() {
    _dio.options.baseUrl = AppConfig.apiUrl;
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        // The Authorization header will be set by the new `setAuthToken` method.
        // Ensure paths are relative to baseUrl '/api/v1/' by stripping a leading '/'
        // so that Dio joins them correctly (e.g., 'users/me' => '/api/v1/users/me').
        final path = options.path;
        if (path.startsWith('/')) {
          options.path = path.substring(1);
        }
        // Log whether Authorization header is present for this request (always)
        final hasAuth = (options.headers['Authorization'] ??
                _dio.options.headers['Authorization']) !=
            null;
        debugPrint(
            '--- API_SERVICE: ${options.method} ${options.path} | Auth header present: $hasAuth');
        return handler.next(options);
      },
      onError: (DioException e, handler) {
        return handler.next(e);
      },
    ));
  }

  Future<T> _handleRequest<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (e, stackTrace) {
      // If we immediately get a 401 on a GET/PUT right after login, retry with backoff.
      // This mitigates transient backend token propagation delays.
      try {
        final method = e.requestOptions.method.toUpperCase();
        final hasAuthHeader = _dio.options.headers['Authorization'] != null ||
            e.requestOptions.headers['Authorization'] != null;
        if (e.response?.statusCode == 401 &&
            hasAuthHeader &&
            (method == 'GET' || method == 'PUT')) {
          const retryDelays = [
            Duration(milliseconds: 600),
            Duration(milliseconds: 1200),
          ];
          for (var i = 0; i < retryDelays.length; i++) {
            final delay = retryDelays[i];
            debugPrint(
                '--- API_SERVICE: 401 on $method ${e.requestOptions.path}. '
                'Retrying in ${delay.inMilliseconds}ms (attempt ${i + 1}/${retryDelays.length})...');
            await Future.delayed(delay);
            try {
              return await request();
            } on DioException {
              // Continue to next attempt; final error will be handled below.
            }
          }
        }
      } catch (_) {
        // Fall through to normal error handling below if retries also fail.
      }
      String errorMessage;
      bool needsActivation = false;

      if (e.response != null) {
        // Handle structured error messages
        if (e.response!.data is Map<String, dynamic>) {
          errorMessage = e.response!.data['message'] ??
              e.response!.data['error'] ??
              'An error occurred.';
          // Handle plain string error messages
        } else if (e.response!.data is String && e.response!.data.isNotEmpty) {
          errorMessage = e.response!.data;
          // Fallback for other unexpected error formats
        } else {
          errorMessage =
              'Received an unexpected error from the server (Status: ${e.response!.statusCode})';
        }

        // Check if this is an account activation error
        if (errorMessage.contains('ACCOUNT_NOT_ACTIVATED') ||
            errorMessage.toLowerCase().contains('account not activated') ||
            errorMessage.toLowerCase().contains('compte non activé')) {
          needsActivation = true;
        }
      } else {
        // Handle network errors where there is no response from the server
        errorMessage =
            e.message ?? 'Network error, please check your connection.';
      }

      LoggerService.error('ApiService DioError: $errorMessage');
      LoggerService.error('URL: ${e.requestOptions.uri}');
      LoggerService.error('Stack Trace: $stackTrace');

      throw ApiException(
        message: errorMessage,
        statusCode: e.response?.statusCode,
        needsActivation: needsActivation,
      );
    } catch (e, stackTrace) {
      LoggerService.error('ApiService Generic Error: $e');
      LoggerService.error('Stack Trace: $stackTrace');
      throw ApiException(message: 'An unexpected error occurred: $e');
    }
  }

  Future<bool> testConnection() async {
    try {
      final response = await _dio.get('/auth/ping');
      LoggerService.info(
          'Backend connectivity test: ${response.statusCode} - ${response.data}');
      return response.statusCode == 200;
    } catch (e) {
      LoggerService.error('Backend connectivity failed: $e');
      return false;
    }
  }

  void setAuthToken(String? token) {
    // Remove the header entirely if the token is null or empty
    if (token == null || token.trim().isEmpty) {
      _dio.options.headers.remove('Authorization');
      debugPrint('--- API_SERVICE: Auth token cleared. ---');
      return;
    }

    // Normalize: trim and ensure exactly one 'Bearer ' prefix (case-insensitive)
    final t = token.trim();
    final bare =
        t.toLowerCase().startsWith('bearer ') ? t.substring(7).trim() : t;
    final sanitized = 'Bearer $bare';
    _dio.options.headers['Authorization'] = sanitized;
    debugPrint(
        '--- API_SERVICE: Auth token updated (Bearer prefix normalized). ---');
  }

  Future<void> logout() async {
    setAuthToken(null);
    LoggerService.info(
        '--- FRONTEND: ApiService logout called, token cleared. ---');
  }

  Future<User> getMe() async {
    return _handleRequest(() async {
      final response = await _dio.get('/users/me');
      return User.fromJson(response.data);
    });
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    _dio.options.headers.remove('Authorization');
    return _handleRequest(() async {
      debugPrint(
          '--- API_SERVICE: Sending POST to /auth/login with email: $email ---');
      final response = await _dio.post(
        '/auth/login',
        data: {'email': email, 'password': password},
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          validateStatus: (status) =>
              status != null && status < 500, // Handle non-200 gracefully
        ),
      );

      if (response.statusCode == 200 && response.data != null) {
        debugPrint(
            '--- API_SERVICE: Login successful, status ${response.statusCode}. Response body: ${jsonEncode(response.data)} ---');
        // Ensure the response data is a Map.
        final responseData = response.data is String
            ? json.decode(response.data) as Map<String, dynamic>
            : response.data as Map<String, dynamic>;
        // Token is no longer stored in ApiService.
        // It will be returned to AuthService, which is responsible for storage and state management.
        return responseData;
      } else {
        // Manually throw a DioException for non-2xx responses so _handleRequest can process it.
        // This ensures our custom error handling logic in _handleRequest is triggered.
        throw DioException.badResponse(
          statusCode: response.statusCode!,
          requestOptions: response.requestOptions,
          response: response,
        );
      }
    });
  }

  Future<User> createUser(String email, String password, List<String> roles,
      {int? n1Id, int? n2Id}) async {
    return _handleRequest(() async {
      final Map<String, dynamic> data = {
        'email': email,
        'password': password,
        'roles': roles,
      };

      if (n1Id != null) {
        data['n1Id'] = n1Id;
      }
      if (n2Id != null) {
        data['n2Id'] = n2Id;
      }

      final response = await _dio.post('/admin/users', data: data);
      return User.fromJson(response.data);
    });
  }

  Future<User> updateUser(int userId,
      {String? email, List<String>? roles, bool? isActive}) async {
    return _handleRequest(() async {
      final response = await _dio.put('/admin/users/$userId', data: {
        if (email != null) 'email': email,
        if (roles != null) 'roles': roles,
        if (isActive != null) 'active': isActive,
      });
      return User.fromJson(response.data);
    });
  }

  Future<void> deleteUser(int userId) async {
    return _handleRequest(() => _dio.delete('/admin/users/$userId'));
  }

  Future<void> forgotPassword(String email) async {
    return _handleRequest(
        () => _dio.post('/auth/forgot-password', data: {'email': email}));
  }

  Future<List<Role>> getRoles() async {
    return _handleRequest(() async {
      final response = await _dio.get('/admin/roles');
      return (response.data as List)
          .map((json) => Role.fromJson(json))
          .toList();
    });
  }

  Future<Role> createRole(String name, List<String> permissions) async {
    return _handleRequest(() async {
      final response = await _dio.post('/admin/roles', data: {
        'name': name,
        'permissions': permissions,
      });
      return Role.fromJson(response.data);
    });
  }

  Future<Role> updateRole(
      int roleId, String name, List<String> permissions) async {
    return _handleRequest(() async {
      final response = await _dio.put('/admin/roles/$roleId', data: {
        'name': name,
        'permissions': permissions,
      });
      return Role.fromJson(response.data);
    });
  }

  Future<void> deleteRole(int roleId) async {
    return _handleRequest(() => _dio.delete('/admin/roles/$roleId'));
  }

  Future<List<AppNotification>> getNotifications() async {
    return _handleRequest(() async {
      final response = await _dio.get('/notifications');
      final data = response.data;
      if (data is Map<String, dynamic>) {
        final dynamic content =
            data['content'] ?? data['items'] ?? data['data'];
        if (content is List) {
          return content.map((json) => AppNotification.fromJson(json)).toList();
        }
      }
      if (data is List) {
        return data.map((json) => AppNotification.fromJson(json)).toList();
      }
      return [];
    });
  }

  Future<Map<String, dynamic>> checkProfileStatus() async {
    return _handleRequest(() async {
      final response = await _dio.get('/employees/profile/status');
      if (response.data is Map<String, dynamic>) {
        return response.data;
      } else {
        throw Exception('Unexpected format for profile status');
      }
    });
  }

  Future<bool> checkManagerStatus() async {
    return _handleRequest(() async {
      try {
        final response = await _dio.get('/employees/manager/status');
        final data = response.data;
        if (data is Map<String, dynamic>) {
          return data['isManager'] ?? false;
        }
        if (data is bool) return data;
        return false;
      } on DioException catch (e) {
        if (e.response?.statusCode == 404) {
          debugPrint(
              '--- API_SERVICE: manager/status not found (404). Assuming not manager.');
          return false;
        }
        rethrow;
      }
    });
  }

  Future<Map<String, dynamic>> getProfile() async {
    return _handleRequest(() async {
      final response = await _dio.get('/employees/profile');
      return response.data;
    });
  }

  Future<Employee> getCurrentEmployeeProfile() async {
    return _handleRequest(() async {
      final response = await _dio.get('/employees/profile/me');
      // Ensure the response data is a Map before parsing.
      final data = response.data is String
          ? json.decode(response.data) as Map<String, dynamic>
          : response.data as Map<String, dynamic>;
      return Employee.fromJson(data);
    });
  }

  Future<List<Employee>> getSubordinates() async {
    return _handleRequest(() async {
      final response = await _dio.get('/employees/subordinates');
      return (response.data as List).map((e) => Employee.fromJson(e)).toList();
    });
  }

  Future<List<Employee>> getAllEmployees() async {
    return _handleRequest(() async {
      final response = await _dio.get('/employees');
      final data = response.data;
      if (data is List) {
        return data
            .map((e) => Employee.fromJson(e as Map<String, dynamic>))
            .toList();
      } else if (data is Map<String, dynamic> && data['content'] is List) {
        final List<dynamic> content = data['content'];
        return content
            .map((e) => Employee.fromJson(e as Map<String, dynamic>))
            .toList();
      } else {
        throw ApiException(
            message: 'Unexpected response format for getAllEmployees');
      }
    });
  }

  Future<Appointment> createAppointment(
      AppointmentRequest appointmentRequest) async {
    return _handleRequest(() async {
      final response = await _dio.post('/appointments/Rendez-vous-spontanee',
          data: appointmentRequest.toJson());
      if (response.data != null && response.data is Map<String, dynamic>) {
        return Appointment.fromJson(response.data);
      } else {
        throw ApiException(
            message:
                'La création du rendez-vous a echoué. Réponse invalide du serveur.');
      }
    });
  }

  Future<Map<String, dynamic>> getAppointments(
      Map<String, dynamic> filters) async {
    return _handleRequest(() async {
      const url = '/appointments/filter';
      LoggerService.info(
          '--- FRONTEND: Calling POST $url with filters: $filters ---');

      final response = await _dio.post(url, data: filters);

      if (response.data is Map<String, dynamic> &&
          response.data.containsKey('content')) {
        final appointments = (response.data['content'] as List)
            .map((item) => Appointment.fromJson(item))
            .toList();
        return {
          'appointments': appointments,
          'totalPages': response.data['totalPages'] ?? 1,
          'totalElements': response.data['totalElements'] ?? 0,
        };
      } else {
        throw Exception('Unexpected response format for getAppointments');
      }
    });
  }

  Future<List<Appointment>> getAppointmentsForEmployee(int employeeId) async {
    final Map<String, dynamic> data =
        await getAppointments({'employeeId': employeeId});
    return data['appointments'] as List<Appointment>;
  }

  Future<List<Appointment>> getMyAppointments({String? status}) async {
    return _handleRequest(() async {
      final params = <String, dynamic>{if (status != null) 'status': status};
      final response = await _dio.get('/appointments/my-appointments',
          queryParameters: params);
      if (response.data is Map<String, dynamic> &&
          response.data.containsKey('content')) {
        final List<dynamic> data = response.data['content'];
        return data
            .map((json) => Appointment.fromJson(json as Map<String, dynamic>))
            .toList();
      } else {
        return [];
      }
    });
  }

  Future<List<Appointment>> getRequestedAppointments() async {
    return _handleRequest(() async {
      final response = await _dio.get('/appointments/requested');
      return (response.data as List)
          .map((e) => Appointment.fromJson(e))
          .toList();
    });
  }

  Future<Appointment> getAppointmentById(int appointmentId) async {
    return _handleRequest(() async {
      final response = await _dio.get('/appointments/$appointmentId');
      return Appointment.fromJson(response.data);
    });
  }

  Future<Appointment> updateAppointment(
      int appointmentId, Map<String, dynamic> updates) async {
    return _handleRequest(() async {
      final response =
          await _dio.put('/appointments/$appointmentId', data: updates);
      return Appointment.fromJson(response.data);
    });
  }

  Future<void> cancelAppointment(int appointmentId, {String? reason}) async {
    return _handleRequest(() async {
      await _dio.post('/appointments/$appointmentId/cancel',
          data: {'reason': reason ?? 'Cancelled by user'});
    });
  }

  Future<void> confirmAppointment(int appointmentId) async {
    return _handleRequest(
        () => _dio.post('/appointments/$appointmentId/confirm'));
  }

  Future<void> proposeAppointmentSlot({
    required int appointmentId,
    required DateTime proposedDate,
    String? comments,
    String? visitMode,
  }) async {
    return _handleRequest(() async {
      await _dio.post('/appointments/$appointmentId/propose-slot', data: {
        'proposedDate': proposedDate.toIso8601String(),
        'comments': comments,
        'visitMode': visitMode,
      });
    });
  }

  Future<void> updateAppointmentStatus(int appointmentId, String status) async {
    return _handleRequest(() => _dio.put(
          '/appointments/$appointmentId/status',
          queryParameters: {'status': status},
        ));
  }

  Future<Map<String, dynamic>> getMedicalRecord(int employeeId) async {
    return _handleRequest(() =>
        _dio.get('/medical-records/$employeeId').then((resp) => resp.data));
  }

  Future<Map<String, dynamic>> createMedicalRecord(
      Map<String, dynamic> recordData) async {
    return _handleRequest(() => _dio
        .post('/medical-records', data: recordData)
        .then((resp) => resp.data));
  }

  Future<Map<String, dynamic>> updateMedicalRecord(
      int recordId, Map<String, dynamic> updates) async {
    return _handleRequest(() => _dio
        .put('/medical-records/$recordId', data: updates)
        .then((resp) => resp.data));
  }

  Future<Map<String, dynamic>> getMedicalFitness(int employeeId) async {
    return _handleRequest(() => _dio
        .get('/employees/medical-fitness/$employeeId')
        .then((resp) => resp.data));
  }

  Future<Map<String, dynamic>> updateMedicalFitness(
      int employeeId, Map<String, dynamic> fitnessData) async {
    return _handleRequest(() => _dio
        .put('/employees/medical-fitness/$employeeId', data: fitnessData)
        .then((resp) => resp.data));
  }

  Future<List<dynamic>> getMedicalFitnessHistory(int employeeId) async {
    return _handleRequest(() => _dio
        .get('/employees/medical-fitness/history/$employeeId')
        .then((resp) => resp.data));
  }

  Future<Map<String, dynamic>> getDashboardStatistics() async {
    return _handleRequest(
        () => _dio.get('/statistics/admin').then((res) => res.data));
  }

  Future<Map<String, dynamic>> getRhDashboardStatistics() async {
    return _handleRequest(() => _dio
        .get('/statistics/rh')
        .then((res) => res.data as Map<String, dynamic>));
  }

  Future<Company> getCompanyProfile() async {
    return _handleRequest(() async {
      final response = await _dio.get('/company-profile');
      return Company.fromJson(response.data);
    });
  }

  Future<Company> updateCompanyProfile(Company companyData) async {
    return _handleRequest(() async {
      final response =
          await _dio.put('/company-profile', data: companyData.toJson());
      return Company.fromJson(response.data);
    });
  }

  Future<Map<String, dynamic>> getSettings() async {
    return _handleRequest(
        () => _dio.get('/admin/settings').then((resp) => resp.data));
  }

  Future<void> updateSettings(Map<String, dynamic> settings) async {
    // Backend expects a JSON array of { key, value } objects (List<Setting>).
    final List<Map<String, String>> payload = settings.entries
        .map((e) => {
              'key': e.key,
              'value': e.value == null ? '' : e.value.toString(),
            })
        .toList();
    return _handleRequest(() => _dio.put('/admin/settings', data: payload));
  }

  Future<List<Map<String, dynamic>>> getAuditLogs(
      {int page = 0, int size = 20}) async {
    return _handleRequest(() async {
      final response = await _dio.get('/admin/audit-logs',
          queryParameters: {'page': page, 'size': size});
      return (response.data['content'] as List).cast<Map<String, dynamic>>();
    });
  }

  Future<List<Employee>> searchEmployees(String query) async {
    return _handleRequest(() async {
      if (query.isEmpty) {
        return [];
      }
      final response =
          await _dio.get('/employees/search', queryParameters: {'name': query});
      return (response.data as List).map((e) => Employee.fromJson(e)).toList();
    });
  }

  Future<int> getUnreadNotificationCount() async {
    return _handleRequest(() async {
      final response = await _dio.get('/notifications/unread-count');
      return response.data['count'] ?? 0;
    });
  }

  Future<List<AppNotification>> getMyNotifications({bool? isRead}) async {
    return _handleRequest(() async {
      final params = <String, dynamic>{
        if (isRead != null) 'isRead': isRead.toString()
      };
      final response = await _dio.get('/notifications/my-notifications',
          queryParameters: params);
      return (response.data['content'] as List)
          .map((json) => AppNotification.fromJson(json))
          .toList();
    });
  }

  Future<void> markNotificationAsRead(int notificationId) async {
    return _handleRequest(
        () => _dio.post('/notifications/$notificationId/mark-as-read'));
  }

  Future<void> markAllNotificationsAsRead() async {
    return _handleRequest(() => _dio.post('/notifications/mark-all-as-read'));
  }

  Future<void> sendAppointmentNotification(
      {required int appointmentId,
      required String notificationType,
      required List<int> recipientIds,
      String? customMessage}) async {
    return _handleRequest(() => _dio.post('/notifications/appointment', data: {
          'appointmentId': appointmentId,
          'notificationType': notificationType,
          'recipientIds': recipientIds,
          if (customMessage != null) 'customMessage': customMessage,
        }));
  }

  Future<void> sendObligatoryVisitNotification(
      {required List<int> employeeIds,
      required String message,
      Map<String, dynamic>? metadata}) async {
    return _handleRequest(
        () => _dio.post('/notifications/obligatory-visit', data: {
              'employeeIds': employeeIds,
              'message': message,
              'type': 'VISITE_OBLIGATOIRE',
              if (metadata != null) 'metadata': metadata,
            }));
  }

  Future<Employee> updateEmployeeProfile(
      EmployeeCreationRequestDTO employeeDetails) async {
    return _handleRequest(() async {
      final response = await _dio.put(
        '/employees/profile',
        data: employeeDetails.toJson(),
      );
      return Employee.fromJson(response.data);
    });
  }

  Future<List<Appointment>> getAppointmentHistory(
      {int page = 0, int size = 20}) async {
    return _handleRequest(() async {
      final response = await _dio.get(
        '/appointments/history',
        queryParameters: {
          'page': page,
          'size': size,
          'sort': 'updatedAt,desc',
        },
      );
      if (response.data != null && response.data['content'] is List) {
        return (response.data['content'] as List)
            .map((e) => Appointment.fromJson(e))
            .toList();
      }
      return [];
    });
  }

  Future<Employee> createEmployee(Map<String, dynamic> employeeData) async {
    return _handleRequest(() async {
      final response = await _dio.post('/employees', data: employeeData);
      return Employee.fromJson(response.data);
    });
  }

  Future<void> deleteEmployeeById(int employeeId) async {
    return _handleRequest(() => _dio.delete('/employees/$employeeId'));
  }

  Future<Appointment> createMandatoryAppointment(
      AppointmentRequest request) async {
    return _handleRequest(() async {
      final response =
          await _dio.post('/appointments/mandatory', data: request.toJson());
      return Appointment.fromJson(response.data);
    });
  }

  Future<void> createObligatoryAppointments(
      List<int> employeeIds, DateTime visitDate, String visitType) async {
    return _handleRequest(() async {
      await _dio.post('/appointments/obligatory', data: {
        'employeeIds': employeeIds,
        'visitDate': visitDate.toIso8601String(),
        'visitType': visitType,
      });
    });
  }

  Future<List<User>> getAllUsers() async {
    return _handleRequest(() async {
      final response =
          await _dio.get('/admin/users', queryParameters: {'fetchAll': true});
      debugPrint('user data : ${response.data.toString()}');
      return (response.data as List).map((e) => User.fromJson(e)).toList();
    });
  }

  Future<List<Alert>> getRhDashboardAlerts() async {
    return _handleRequest(() async {
      final response = await _dio.get('/statistics/rh/alerts');
      return (response.data as List)
          .map((json) => Alert.fromJson(json))
          .toList();
    });
  }

  Future<List<Activity>> getRhDashboardActivities() async {
    return _handleRequest(() async {
      final response = await _dio.get('/statistics/rh/activities');
      return (response.data as List)
          .map((json) => Activity.fromJson(json))
          .toList();
    });
  }

  Future<DoctorDashboardData> getDoctorDashboardData() async {
    return _handleRequest(() async {
      final response = await _dio.get('/doctor/dashboard');
      return DoctorDashboardData.fromJson(response.data);
    });
  }

  Future<NurseDashboardData> getNurseDashboardData() async {
    return _handleRequest(() async {
      final response = await _dio.get('/nurse/dashboard');
      return NurseDashboardData.fromJson(response.data);
    });
  }

  Future<AdminDashboardData> getAdminDashboardData() async {
    return _handleRequest(() async {
      final response = await _dio.get('/admin/dashboard');
      return AdminDashboardData.fromJson(response.data);
    });
  }

  Future<List<MedicalCertificate>> getMedicalCertificates() async {
    return _handleRequest(() async {
      final response = await _dio.get('/hr/medical-certificates');
      return (response.data as List)
          .map((json) => MedicalCertificate.fromJson(json))
          .toList();
    });
  }

  Future<List<WorkAccident>> getWorkAccidents() async {
    return _handleRequest(() async {
      final response = await _dio.get('/hr/work-accidents');
      return (response.data as List)
          .map((json) => WorkAccident.fromJson(json))
          .toList();
    });
  }

  Future<void> requestMandatoryVisits(
      List<int> employeeIds, String visitType) async {
    try {
      await _dio.post('/hr/mandatory-visits', data: {
        'employeeIds': employeeIds,
        'visitType': visitType,
      });
    } catch (e) {
      // Handle error
      LoggerService.error('Failed to request mandatory visits: $e');
      rethrow;
    }
  }

  Future<HseDashboardData> getHseDashboardData() async {
    return _handleRequest(() async {
      final response = await _dio.get('/hse/dashboard');
      return HseDashboardData.fromJson(response.data);
    });
  }

  Future<void> activateAccount(String token) async {
    return _handleRequest(() async {
      await _dio.post('/account/activate', data: {'token': token});
    });
  }

  Future<void> resendActivationCode(String email) async {
    return _handleRequest(() async {
      await _dio.post('/account/resend-activation', data: {'email': email});
    });
  }

  // Medical Documents API Methods

  /// Get all medical documents
  Future<List<MedicalDocument>> getAllMedicalDocuments() async {
    return _handleRequest(() async {
      final response = await _dio.get('medical-document');
      return (response.data as List<dynamic>)
          .map((json) => MedicalDocument.fromJson(json as Map<String, dynamic>))
          .toList();
    });
  }

  /// Get a medical document by its document ID
  Future<MedicalDocument> getMedicalDocumentById(int documentId) async {
    return _handleRequest(() async {
      final response = await _dio.get('medical-document/$documentId');
      return MedicalDocument.fromJson(response.data as Map<String, dynamic>);
    });
  }

  /// Get a medical document by employee ID
  Future<MedicalDocument> getMedicalDocumentByEmployeeId(int employeeId) async {
    return _handleRequest(() async {
      final response = await _dio.get('medical-document/employee/$employeeId');
      return MedicalDocument.fromJson(response.data as Map<String, dynamic>);
    });
  }

  /// Search medical documents with optional filters
  Future<List<MedicalDocument>> searchMedicalDocuments({
    String? firstName,
    String? lastName,
    String? registrationNumber,
    String? jobTitle,
    String? gender,
    String? birthDate,
  }) async {
    return _handleRequest(() async {
      final params = <String, dynamic>{};
      if (firstName != null && firstName.isNotEmpty)
        params['firstName'] = firstName;
      if (lastName != null && lastName.isNotEmpty)
        params['lastName'] = lastName;
      if (registrationNumber != null && registrationNumber.isNotEmpty)
        params['registrationNumber'] = registrationNumber;
      if (jobTitle != null && jobTitle.isNotEmpty)
        params['jobTitle'] = jobTitle;
      if (gender != null && gender.isNotEmpty && gender != 'ALL')
        params['gender'] = gender;
      if (birthDate != null && birthDate.isNotEmpty)
        params['birthDate'] = birthDate;

      final response =
          await _dio.get('medical-document/search', queryParameters: params);
      return (response.data as List<dynamic>)
          .map((json) => MedicalDocument.fromJson(json as Map<String, dynamic>))
          .toList();
    });
  }

  /// Create a new medical document for an employee
  Future<MedicalDocument> createMedicalDocument(
      int employeeId, Map<String, dynamic> documentData) async {
    return _handleRequest(() async {
      final data = Map<String, dynamic>.from(documentData);
      data['id'] =
          employeeId; // The backend expects the employee ID in the body
      final response =
          await _dio.post('medical-document/employee/$employeeId', data: data);
      return MedicalDocument.fromJson(response.data as Map<String, dynamic>);
    });
  }

  /// Update a medical document by employee ID
  Future<MedicalDocument> updateMedicalDocumentByEmployeeId(
      int employeeId, Map<String, dynamic> documentData) async {
    return _handleRequest(() async {
      final response = await _dio.put('medical-document/employee/$employeeId',
          data: documentData);
      return MedicalDocument.fromJson(response.data as Map<String, dynamic>);
    });
  }

  /// Update a medical document by document ID
  Future<MedicalDocument> updateMedicalDocumentById(
      int documentId, Map<String, dynamic> documentData) async {
    return _handleRequest(() async {
      final response =
          await _dio.put('medical-document/$documentId', data: documentData);
      return MedicalDocument.fromJson(response.data as Map<String, dynamic>);
    });
  }

  /// Delete a medical document by document ID
  Future<void> deleteMedicalDocument(int documentId) async {
    return _handleRequest(() async {
      await _dio.delete('medical-document/$documentId');
    });
  }

  /// Upload files for a medical document
  Future<void> uploadMedicalDocumentFiles(
      int documentId, List<String> filePaths) async {
    return _handleRequest(() async {
      final formData = FormData();
      for (final filePath in filePaths) {
        formData.files.add(MapEntry(
          'files',
          await MultipartFile.fromFile(filePath),
        ));
      }
      await _dio.post('medical-document/$documentId/files', data: formData);
    });
  }

  /// Download a medical document file
  Future<List<int>> downloadMedicalDocumentFile(
      int documentId, String gridFsId) async {
    return _handleRequest(() async {
      final response = await _dio.get(
        'medical-document/$documentId/file/$gridFsId',
        options: Options(responseType: ResponseType.bytes),
      );
      return response.data as List<int>;
    });
  }
}
