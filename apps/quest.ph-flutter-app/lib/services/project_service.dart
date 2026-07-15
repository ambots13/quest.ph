import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:quest_ph_app/models/job.dart';

const String _baseUrl = String.fromEnvironment('BASE_URL') + '/projects';

class ProjectService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<String?> _getToken() async {
    final user = _auth.currentUser;
    if (user == null) {
      return null;
    }
    return await user.getIdToken();
  }

  Future<List<Job>> getMyProjects() async {
    final token = await _getToken();
    if (token == null) {
      throw Exception('User not authenticated');
    }

    final response = await http.get(
      Uri.parse('$_baseUrl/my-projects'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final List<dynamic> jobJson = jsonDecode(response.body);
      return jobJson.map((json) => Job.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load projects: ${response.body}');
    }
  }

  Future<List<Job>> getCompletedProjects(String userId) async {
    final token = await _getToken();
    if (token == null) {
      throw Exception('User not authenticated');
    }

    final response = await http.get(
      Uri.parse('$_baseUrl/user/$userId/completed'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final List<dynamic> jobJson = jsonDecode(response.body);
      return jobJson.map((json) => Job.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load completed projects: ${response.body}');
    }
  }
}
