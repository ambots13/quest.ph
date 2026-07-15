import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:quest_ph_app/models/job.dart';
import 'package:quest_ph_app/models/user_profile.dart';

const String _rootBaseUrl = String.fromEnvironment('BASE_URL');
const String _jobsUrl = '$_rootBaseUrl/jobs';

class JobService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<String> fundJob(String jobId) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('User not authenticated');
      final token = await user.getIdToken();

      final response = await http.post(
        Uri.parse('$_rootBaseUrl/payments/fund'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'jobId': jobId}),
      );

      if (response.statusCode == 201) {
        final body = jsonDecode(response.body);
        return body['invoiceUrl'];
      } else {
        throw Exception('Failed to fund job: ${response.body}');
      }
    } catch (e) {
      print('Error funding job: $e');
      rethrow;
    }
  }

  Stream<Job> getJobStream(String jobId) {
    return _firestore.collection('jobs').doc(jobId).snapshots().map((doc) {
      return Job.fromFirestore(doc);
    });
  }

  Future<void> releaseFunds(String jobId) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('User not authenticated');
      final token = await user.getIdToken();

      final response = await http.post(
        Uri.parse('$_rootBaseUrl/payments/release'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'jobId': jobId}),
      );

      if (response.statusCode != 201) {
        throw Exception('Failed to release funds: ${response.body}');
      }
    } catch (e) {
      print('Error releasing funds: $e');
      rethrow;
    }
  }

  Future<List<UserProfile>> getApplicantsForJob(String jobId) async {
    try {
      // 1. Fetch the applications for the given job.
      final applicationsSnapshot = await _firestore
          .collection('applications')
          .where('jobId', isEqualTo: jobId)
          .orderBy('appliedAt', descending: true)
          .get();

      if (applicationsSnapshot.docs.isEmpty) {
        return [];
      }

      // 2. Extract the applicant IDs.
      final applicantIds = applicationsSnapshot.docs.map((doc) => doc['applicantId'] as String).toList();

      if (applicantIds.isEmpty) {
        return [];
      }

      // 3. Fetch all the corresponding user profiles.
      final profilesSnapshot = await _firestore.collection('user_profiles').where(FieldPath.documentId, whereIn: applicantIds).get();

      // 4. Create a map for easy profile lookup.
      final profilesMap = {for (var doc in profilesSnapshot.docs) doc.id: UserProfile.fromFirestore(doc)};

      // 5. Build the final, sorted list of profiles based on application order.
      final sortedProfiles = applicantIds
          .map((id) => profilesMap[id])
          .where((profile) => profile != null)
          .cast<UserProfile>()
          .toList();

      return sortedProfiles;
    } catch (e) {
      print('Error fetching applicants for job: $e');
      rethrow;
    }
  }

  Future<List<Job>> getAppliedJobs() async {
    final token = await _getToken();
    if (token == null) {
      throw Exception('User not authenticated');
    }

    final response = await http.get(
      Uri.parse('$_jobsUrl/applied'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final List<dynamic> jobJson = jsonDecode(response.body);
      return jobJson.map((json) => Job.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load applied jobs: ${response.body}');
    }
  }

  Future<void> applyForJob(String jobId) async {
    final token = await _getToken();
    if (token == null) {
      throw Exception('User not authenticated');
    }

    final response = await http.post(
      Uri.parse('$_jobsUrl/$jobId/apply'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 201) {
      throw Exception('Failed to apply for job: ${response.body}');
    }
  }

  Future<void> cancelApplication(String jobId) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('User not authenticated');
    }
    final token = await _getToken();
    if (token == null) {
      throw Exception('User not authenticated');
    }

    final response = await http.delete(
      Uri.parse('$_jobsUrl/$jobId/applications/${user.uid}'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to cancel application: ${response.body}');
    }
  }

  Future<String?> _getToken() async {
    final user = _auth.currentUser;
    if (user == null) {
      return null;
    }
    return await user.getIdToken();
  }

  Future<Job> createJob(Job job) async {
    final token = await _getToken();
    if (token == null) {
      throw Exception('User not authenticated');
    }

    final response = await http.post(
      Uri.parse(_jobsUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(job.toCreateDto()),
    );

    if (response.statusCode == 201) {
      return Job.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to create job: ${response.body}');
    }
  }

  Future<List<Job>> getJobs({String? userId}) async {
    final token = await _getToken();
    if (token == null) {
      throw Exception('User not authenticated');
    }

    String url = _jobsUrl;
    if (userId != null) {
      url = '$_jobsUrl?postedBy=$userId';
    }

    final response = await http.get(
      Uri.parse(url),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final List<dynamic> jobJson = jsonDecode(response.body);
      return jobJson.map((json) => Job.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load jobs: ${response.body}');
    }
  }

  Future<Job> getJobById(String jobId) async {
    final token = await _getToken();
    if (token == null) {
      throw Exception('User not authenticated');
    }

    final response = await http.get(
      Uri.parse('$_jobsUrl/$jobId'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return Job.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to load job: ${response.body}');
    }
  }

  Future<Job> updateJob(Job job) async {
    final token = await _getToken();
    if (token == null) {
      throw Exception('User not authenticated');
    }

    final response = await http.put(
      Uri.parse('$_jobsUrl/${job.id}'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(job.toUpdateDto()),
    );

    if (response.statusCode == 200) {
      return Job.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to update job: ${response.body}');
    }
  }

  Future<void> deleteJob(String jobId) async {
    final token = await _getToken();
    if (token == null) {
      throw Exception('User not authenticated');
    }

    final response = await http.delete(
      Uri.parse('$_jobsUrl/$jobId'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 204) {
      throw Exception('Failed to delete job: ${response.body}');
    }
  }

  Future<Job> acceptApplicant(String jobId, String applicantId) async {
    final token = await _getToken();
    if (token == null) {
      throw Exception('User not authenticated');
    }

    final response = await http.post(
      Uri.parse('$_jobsUrl/$jobId/accept-applicant/$applicantId'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 201) {
      return Job.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to accept applicant: ${response.body}');
    }
  }
}