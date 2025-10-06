import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'dart:io';
import 'package:provider/provider.dart';
import 'package:dio/dio.dart';

import '../../shared/config/app_theme.dart';
import '../../shared/services/auth_service.dart';

/// Debug screen to test medical documents API connection
class MedicalDocumentsDebugScreen extends StatefulWidget {
  const MedicalDocumentsDebugScreen({super.key});

  @override
  State<MedicalDocumentsDebugScreen> createState() =>
      _MedicalDocumentsDebugScreenState();
}

class _MedicalDocumentsDebugScreenState
    extends State<MedicalDocumentsDebugScreen> {
  String _debugOutput = '';
  bool _isLoading = false;

  Future<void> _testApiEndpoints() async {
    setState(() {
      _isLoading = true;
      _debugOutput = 'Testing API endpoints...\n\n';
    });

    try {
      final authService = Provider.of<AuthService>(context, listen: false);

      // Test current user info
      _addOutput('=== AUTH INFO ===');
      final user = authService.user;
      if (user != null) {
        _addOutput('User: ${user.username}');
        _addOutput('Email: ${user.email}');
        _addOutput('Roles: ${user.roles.join(', ')}');
        _addOutput('Token exists: ${authService.token != null}');
        if (user.employee != null) {
          _addOutput('Employee: ${user.employee!.fullName}');
        }
      } else {
        _addOutput('No user logged in');
      }

      _addOutput('\n=== TESTING ENDPOINTS ===');

      // Test direct Dio requests to understand the issue
      final dio = Dio();
      // Use the correct base URL - medical document endpoints are directly under /api
      if (kIsWeb) {
        dio.options.baseUrl = '/api'; // For web (Docker), use relative path
      } else if (Platform.isAndroid) {
        dio.options.baseUrl =
            'http://10.0.2.2:8081/api'; // For Android emulator
      } else {
        dio.options.baseUrl =
            'http://localhost:8081/api'; // For other platforms
      }

      // Add auth token if available
      if (authService.token != null) {
        dio.options.headers['Authorization'] = 'Bearer ${authService.token}';
      }

      // Test 1: Check if medical-document endpoint exists
      try {
        _addOutput('Testing GET medical-document...');
        final response = await dio.get('medical-document');
        _addOutput('✅ Success: ${response.statusCode}');
        if (response.data is List) {
          _addOutput('Response: List with ${response.data.length} items');
        } else {
          _addOutput(
              'Response: ${response.data.toString().substring(0, 200)}...');
        }
      } catch (e) {
        if (e is DioException) {
          _addOutput('❌ Error: ${e.response?.statusCode} - ${e.message}');
          if (e.response?.data != null) {
            _addOutput('Error details: ${e.response?.data}');
          }
        } else {
          _addOutput('❌ Unknown error: $e');
        }
      }

      // Test 2: Try search endpoint
      try {
        _addOutput('\nTesting GET medical-document/search...');
        final response = await dio.get('medical-document/search');
        _addOutput('✅ Search Success: ${response.statusCode}');
        if (response.data is List) {
          _addOutput(
              'Search Response: List with ${response.data.length} items');
        }
      } catch (e) {
        if (e is DioException) {
          _addOutput(
              '❌ Search Error: ${e.response?.statusCode} - ${e.message}');
        }
      }

      // Test 3: Try creating a medical document for employee ID 1
      try {
        _addOutput('\nTesting POST medical-document/employee/1...');
        final createData = {
          'firstName': 'Flutter',
          'lastName': 'Test',
          'gender': 'Male',
          'jobTitle': 'Mobile Developer',
          'registrationNumber': 'FLT001',
          'height': 175.0,
          'weight': 70.0,
          'doctor': 'Dr. Flutter'
        };
        final response =
            await dio.post('medical-document/employee/1', data: createData);
        _addOutput('✅ Create Success: ${response.statusCode}');
        _addOutput(
            'Created document: ${response.data.toString().substring(0, 200)}...');
      } catch (e) {
        if (e is DioException) {
          _addOutput(
              '❌ Create Error: ${e.response?.statusCode} - ${e.message}');
        }
      }
    } catch (e) {
      _addOutput('Fatal error: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _addOutput(String message) {
    setState(() {
      _debugOutput += '$message\n';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Medical Documents API Debug',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppTheme.textOnPrimary,
          ),
        ),
        backgroundColor: AppTheme.primaryColor,
        elevation: 0,
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              gradient: AppTheme.primaryGradient,
            ),
            child: Column(
              children: [
                const Text(
                  'API Endpoint Debugging Tool',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textOnPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'This tool helps diagnose API endpoint issues',
                  style: TextStyle(
                    color: AppTheme.textOnPrimary,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _isLoading ? null : _testApiEndpoints,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppTheme.primaryColor,
                  ),
                  child: _isLoading
                      ? const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            SizedBox(width: 8),
                            Text('Testing...'),
                          ],
                        )
                      : const Text('Run API Tests'),
                ),
              ],
            ),
          ),
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Debug Output:',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: SingleChildScrollView(
                        child: Text(
                          _debugOutput.isEmpty
                              ? 'No output yet. Click "Run API Tests" to begin.'
                              : _debugOutput,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
