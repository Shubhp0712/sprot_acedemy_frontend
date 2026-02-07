import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';
import '../models/test_result.dart';

class ApiService {
  // Update this with your backend URL
  // Use 10.0.2.2 for Android emulator, or your computer's IP for physical device
  static const String baseUrl = 'http://localhost:8000/api';
  static const Duration timeout = Duration(seconds: 10);
  
  // User endpoints
  Future<UserModel?> registerUser(UserModel user) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/users/register'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode(user.toJson()),
          )
          .timeout(timeout);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return UserModel.fromJson(json.decode(response.body));
      }
      return null;
    } catch (e) {
      print('Error registering user: $e');
      return null;
    }
  }

  Future<UserModel?> loginUser(String userId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/users/$userId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return UserModel.fromJson(json.decode(response.body));
      }
      return null;
    } catch (e) {
      print('Error logging in: $e');
      return null;
    }
  }

  // Test result endpoints
  Future<bool> uploadTestResult(TestResult result, File? videoFile) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/tests/upload'),
      );

      // Add test result data
      request.fields['data'] = json.encode(result.toJson());

      // Add video file if available
      if (videoFile != null && await videoFile.exists()) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'video',
            videoFile.path,
          ),
        );
      }

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print('Error uploading test result: $e');
      return false;
    }
  }

  Future<List<TestResult>> getUserResults(String userId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/tests/user/$userId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        return data.map((json) => TestResult.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching user results: $e');
      return [];
    }
  }

  // AI Analysis endpoint
  Future<Map<String, dynamic>?> analyzeVideo(
    File videoFile,
    String testType,
  ) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/ai/analyze'),
      );

      request.fields['testType'] = testType;
      request.files.add(
        await http.MultipartFile.fromPath(
          'video',
          videoFile.path,
        ),
      );

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return null;
    } catch (e) {
      print('Error analyzing video: $e');
      return null;
    }
  }

  // Leaderboard endpoint
  Future<List<Map<String, dynamic>>> getLeaderboard(String testType) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/leaderboard/$testType'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return List<Map<String, dynamic>>.from(json.decode(response.body));
      }
      return [];
    } catch (e) {
      print('Error fetching leaderboard: $e');
      return [];
    }
  }

  // Sync offline data
  Future<bool> syncOfflineData(List<TestResult> results) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/tests/sync'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'results': results.map((r) => r.toJson()).toList(),
        }),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error syncing data: $e');
      return false;
    }
  }
}
