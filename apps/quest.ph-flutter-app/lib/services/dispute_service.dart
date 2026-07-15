import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:quest_ph_app/models/dispute.dart';

const String _rootBaseUrl = String.fromEnvironment('BASE_URL', defaultValue: 'http://127.0.0.1:3000');
const String _disputesUrl = '$_rootBaseUrl/disputes';

class DisputeService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<String?> _getToken() async {
    final user = _auth.currentUser;
    if (user == null) {
      return null;
    }
    return await user.getIdToken();
  }

  Future<Dispute> triggerDispute(String jobId) async {
    final token = await _getToken();
    if (token == null) {
      throw Exception('User not authenticated');
    }

    final response = await http.post(
      Uri.parse('$_disputesUrl/trigger'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'jobId': jobId}),
    );

    if (response.statusCode == 201) {
      return Dispute.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to trigger dispute: ${response.body}');
    }
  }

  Future<Dispute> makeOffer(String disputeId, double amount) async {
    final token = await _getToken();
    if (token == null) {
      throw Exception('User not authenticated');
    }

    final response = await http.post(
      Uri.parse('$_disputesUrl/$disputeId/offer'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'amount': amount}),
    );

    if (response.statusCode == 201) {
      return Dispute.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to make offer: ${response.body}');
    }
  }

  Future<Dispute> acceptOffer(String disputeId) async {
    final token = await _getToken();
    if (token == null) {
      throw Exception('User not authenticated');
    }

    final response = await http.post(
      Uri.parse('$_disputesUrl/$disputeId/accept'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 201) {
      return Dispute.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to accept offer: ${response.body}');
    }
  }

  Future<Dispute> requestArbitration(String disputeId) async {
    final token = await _getToken();
    if (token == null) {
      throw Exception('User not authenticated');
    }

    final response = await http.post(
      Uri.parse('$_disputesUrl/$disputeId/request-arbitration'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 201) {
      return Dispute.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to request arbitration: ${response.body}');
    }
  }

  Future<Dispute> resolveArbitration(String disputeId, String winningPartyId, String adminNotes) async {
    final token = await _getToken();
    if (token == null) {
      throw Exception('User not authenticated');
    }

    final response = await http.post(
      Uri.parse('$_disputesUrl/$disputeId/resolve-arbitration'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'winningPartyId': winningPartyId,
        'adminNotes': adminNotes,
      }),
    );

    if (response.statusCode == 201) {
      return Dispute.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to resolve arbitration: ${response.body}');
    }
  }

  Future<List<Dispute>> getDisputes({String? status}) async {
    final token = await _getToken();
    if (token == null) {
      throw Exception('User not authenticated');
    }

    String url = _disputesUrl;
    if (status != null) {
      url = '$_disputesUrl?status=$status';
    }

    final response = await http.get(
      Uri.parse(url),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final List<dynamic> disputesJson = jsonDecode(response.body);
      return disputesJson.map((json) => Dispute.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load disputes: ${response.body}');
    }
  }

  Stream<Dispute?> getDisputeStream(String jobId, String currentUserUid, bool isClient) {
    Query<Map<String, dynamic>> query = _firestore.collection('disputes').where('jobId', isEqualTo: jobId);

    if (isClient) {
      query = query.where('clientId', isEqualTo: currentUserUid);
    } else {
      query = query.where('freelancerId', isEqualTo: currentUserUid);
    }

    return query
        .limit(1)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isEmpty) {
        return null;
      }
      return Dispute.fromFirestore(snapshot.docs.first);
    });
  }
}
