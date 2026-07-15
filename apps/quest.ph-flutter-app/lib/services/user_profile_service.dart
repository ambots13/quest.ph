import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:quest_ph_app/models/user_profile.dart';
import 'package:quest_ph_app/models/work_experience.dart'; // Import WorkExperience model
import 'package:quest_ph_app/models/portfolio_item.dart'; // Import PortfolioItem model
import 'package:quest_ph_app/models/payment_details.dart';
import 'package:http/http.dart' as http;
import 'dart:typed_data';
import 'package:quest_ph_app/providers/user_provider.dart'; // Import UserProvider

const String _baseUrl = String.fromEnvironment('BASE_URL');

class UserProfileService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // --- Payment Details Methods ---

  Future<void> savePaymentDetails(PaymentDetails details) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('User not authenticated');
      final token = await user.getIdToken();

      final response = await http.put(
        Uri.parse('$_baseUrl/profiles/payment-details'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(details.toJson()),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to save payment details: ${response.body}');
      }
    } catch (e) {
      print('Error saving payment details: $e');
      rethrow;
    }
  }

  Future<PaymentDetails?> getPaymentDetails() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return null;
      final token = await user.getIdToken();

      final response = await http.get(
        Uri.parse('$_baseUrl/profiles/payment-details'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body);
        if (body.isEmpty) return null;
        return PaymentDetails.fromJson(body);
      } else {
        throw Exception('Failed to fetch payment details: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching payment details: $e');
      return null;
    }
  }

  // --- (Existing Work Experience methods) ---

  Future<List<WorkExperience>> getExperiences({String? userId}) async {
    try {
      final user = _auth.currentUser;
      String? token;
      if (user != null) {
        token = await user.getIdToken();
      }

      final url = userId != null
          ? '$_baseUrl/profiles/experience/user/$userId'
          : '$_baseUrl/profiles/experience';

      final headers = <String, String>{};
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }

      final response = await http.get(
        Uri.parse(url),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> body = jsonDecode(response.body);
        return body.map((dynamic item) => WorkExperience.fromJson(item)).toList();
      } else {
        throw Exception('Failed to load experiences: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching experiences: $e');
      rethrow;
    }
  }

  Future<WorkExperience> addExperience(WorkExperience experience) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }
      final token = await user.getIdToken();

      final response = await http.post(
        Uri.parse('$_baseUrl/profiles/experience'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(experience.toJson()),
      );

      if (response.statusCode == 201) {
        return WorkExperience.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Failed to add experience: ${response.body}');
      }
    } catch (e) {
      print('Error adding experience: $e');
      rethrow;
    }
  }

  Future<WorkExperience> updateExperience(WorkExperience experience) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }
      final token = await user.getIdToken();

      final response = await http.put(
        Uri.parse('$_baseUrl/profiles/experience/${experience.id}'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(experience.toJson()),
      );

      if (response.statusCode == 200) {
        return WorkExperience.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Failed to update experience: ${response.body}');
      }
    } catch (e) {
      print('Error updating experience: $e');
      rethrow;
    }
  }

  Future<void> deleteExperience(String id) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }
      final token = await user.getIdToken();

      final response = await http.delete(
        Uri.parse('$_baseUrl/profiles/experience/$id'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to delete experience: ${response.body}');
      }
    } catch (e) {
      print('Error deleting experience: $e');
      rethrow;
    }
  }

  // --- Portfolio Methods ---

  Future<List<PortfolioItem>> getPortfolioItems({String? userId}) async {
    try {
      final user = _auth.currentUser;
      String? token;
      if (user != null) {
        token = await user.getIdToken();
      }

      final url = userId != null
          ? '$_baseUrl/profiles/portfolio/user/$userId'
          : '$_baseUrl/profiles/portfolio';

      final headers = <String, String>{};
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }

      final response = await http.get(
        Uri.parse(url),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> body = jsonDecode(response.body);
        return body.map((dynamic item) => PortfolioItem.fromJson(item)).toList();
      } else {
        throw Exception('Failed to load portfolio items: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching portfolio items: $e');
      rethrow;
    }
  }

  Future<PortfolioItem> addPortfolioItem(PortfolioItem item) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }
      final token = await user.getIdToken();

      final response = await http.post(
        Uri.parse('$_baseUrl/profiles/portfolio'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(item.toJson()),
      );

      if (response.statusCode == 201) {
        return PortfolioItem.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Failed to add portfolio item: ${response.body}');
      }
    } catch (e) {
      print('Error adding portfolio item: $e');
      rethrow;
    }
  }

  Future<PortfolioItem> updatePortfolioItem(PortfolioItem item) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }
      final token = await user.getIdToken();

      final response = await http.put(
        Uri.parse('$_baseUrl/profiles/portfolio/${item.id}'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(item.toJson()),
      );

      if (response.statusCode == 200) {
        return PortfolioItem.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Failed to update portfolio item: ${response.body}');
      }
    } catch (e) {
      print('Error updating portfolio item: $e');
      rethrow;
    }
  }

  Future<void> deletePortfolioItem(String id) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }
      final token = await user.getIdToken();

      final response = await http.delete(
        Uri.parse('$_baseUrl/profiles/portfolio/$id'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to delete portfolio item: ${response.body}');
      }
    } catch (e) {
      print('Error deleting portfolio item: $e');
      rethrow;
    }
  }

  Future<String> uploadPortfolioImage(String userId, Uint8List imageBytes, String imageName) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }
      final token = await user.getIdToken();

      // 1. Get the signed URL from the backend
      final response = await http.post(
        Uri.parse('$_baseUrl/profiles/portfolio/generate-upload-url'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'fileName': imageName}),
      );

      if (response.statusCode != 201) {
        throw Exception('Failed to get signed URL: ${response.body}');
      }

      final responseData = jsonDecode(response.body);
      final String signedUrl = responseData['signedUrl'];
      final String publicUrl = responseData['publicUrl'];

      // 2. Upload the image data to the signed URL
      final uploadResponse = await http.put(
        Uri.parse(signedUrl),
        headers: {
          'Content-Type': 'application/octet-stream',
        },
        body: imageBytes,
      );

      if (uploadResponse.statusCode != 200) {
        throw Exception('Failed to upload image: ${uploadResponse.body}');
      }

      // 3. Return the public URL of the uploaded file
      return publicUrl;
    } catch (e) {
      print('Error uploading portfolio image: $e');
      rethrow;
    }
  }

  // ... (Existing uploadProfilePicture and other methods) ...

  Future<String> uploadProfilePicture(String userId, Uint8List imageBytes, String imageName) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }
      final token = await user.getIdToken();

      // 1. Get the signed URL from the backend
      final response = await http.post(
        Uri.parse('$_baseUrl/profiles/generate-upload-url'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'fileName': imageName}),
      );

      if (response.statusCode != 201) {
        throw Exception('Failed to get signed URL: ${response.body}');
      }

      final responseData = jsonDecode(response.body);
      final String signedUrl = responseData['signedUrl'];
      final String publicUrl = responseData['publicUrl'];

      // 2. Upload the image data to the signed URL
      final uploadResponse = await http.put(
        Uri.parse(signedUrl),
        headers: {
          'Content-Type': 'application/octet-stream',
        },
        body: imageBytes,
      );

      if (uploadResponse.statusCode != 200) {
        throw Exception('Failed to upload image: ${uploadResponse.body}');
      }

      // 3. Return the public URL of the uploaded file
      return publicUrl;
    } catch (e) {
      print('Error uploading profile picture: $e');
      rethrow;
    }
  }

  Future<List<UserProfile>> getFreelancers() async {
    try {
      final querySnapshot = await _firestore
          .collection('user_profiles')
          .where('userRole', isEqualTo: 'freelancer')
          .get();
      return querySnapshot.docs.map((doc) => UserProfile.fromFirestore(doc)).toList();
    } catch (e) {
      print('Error fetching freelancers: $e');
      return [];
    }
  }

  Future<UserProfile?> getUserProfile(String userId) async {
    try {
      final docSnapshot = await _firestore.collection('user_profiles').doc(userId).get();
      if (docSnapshot.exists) {
        final userProfile = UserProfile.fromFirestore(docSnapshot);

        // Fetch number of projects from backend
        final user = _auth.currentUser;
        if (user == null) {
          throw Exception('User not authenticated');
        }
        final token = await user.getIdToken();

        int numberOfProjects = 0;
        int jobsPosted = 0; // New variable
        if (userProfile.userRole == UserRole.client) {
          final response = await http.get(
            Uri.parse('$_baseUrl/jobs/count/client/$userId/posted'), // Updated endpoint
            headers: {'Authorization': 'Bearer $token'},
          );
          if (response.statusCode == 200) {
            jobsPosted = jsonDecode(response.body);
          } else {
            print('Error fetching client job count: ${response.body}');
          }
        } else if (userProfile.userRole == UserRole.freelancer) {
          final response = await http.get(
            Uri.parse('$_baseUrl/jobs/count/freelancer/$userId'),
            headers: {'Authorization': 'Bearer $token'},
          );
          if (response.statusCode == 200) {
            numberOfProjects = jsonDecode(response.body);
          } else {
            print('Error fetching freelancer project count: ${response.body}');
          }
        }

        // Return a new UserProfile with the fetched numberOfProjects
        return UserProfile(
          uid: userProfile.uid,
          displayName: userProfile.displayName,
          email: userProfile.email,
          tagline: userProfile.tagline,
          aboutMe: userProfile.aboutMe,
          skills: userProfile.skills,
          profilePictureUrl: userProfile.profilePictureUrl,
          portfolioLink: userProfile.portfolioLink,
          experienceHistory: userProfile.experienceHistory,
          educationHistory: userProfile.educationHistory,
          hourlyRate: userProfile.hourlyRate,
          currency: userProfile.currency,
          availability: userProfile.availability,
          userRole: userProfile.userRole,
          createdAt: userProfile.createdAt,
          updatedAt: userProfile.updatedAt,
          numberOfProjects: numberOfProjects,
          jobsPosted: jobsPosted, // Set the fetched number of jobs posted
        );
      }
      return null;
    } catch (e) {
      print('Error fetching user profile: $e');
      return null;
    }
  }

  Future<void> createUserProfile(UserProfile profile) async {
    try {
      await _firestore.collection('user_profiles').doc(profile.uid).set(profile.toFirestore());
    } catch (e) {
      print('Error creating user profile: $e');
      rethrow;
    }
  }

  Future<UserProfile?> updateUserProfile(String userId, Map<String, dynamic> updates) async {
    try {
      await _firestore.collection('user_profiles').doc(userId).update(updates);
      // Fetch the updated profile to return it
      return await getUserProfile(userId);
    } catch (e) {
      print('Error updating user profile: $e');
      rethrow;
    }
  }

  // --- Education Helper Methods ---

  Future<void> addEducation(String userId, Map<String, String> educationItem) async {
    try {
      final userProfile = await getUserProfile(userId);
      if (userProfile != null) {
        final updatedEducation = List<Map<String, String>>.from(userProfile.educationHistory);
        updatedEducation.add(educationItem);
        await updateUserProfile(userId, {'educationHistory': updatedEducation});
      }
    } catch (e) {
      print('Error adding education: $e');
      rethrow;
    }
  }

  Future<void> updateEducation(String userId, int index, Map<String, String> educationItem) async {
    try {
      final userProfile = await getUserProfile(userId);
      if (userProfile != null) {
        final updatedEducation = List<Map<String, String>>.from(userProfile.educationHistory);
        if (index >= 0 && index < updatedEducation.length) {
          updatedEducation[index] = educationItem;
          await updateUserProfile(userId, {'educationHistory': updatedEducation});
        }
      }
    } catch (e) {
      print('Error updating education: $e');
      rethrow;
    }
  }

  Future<void> deleteEducation(String userId, int index) async {
    try {
      final userProfile = await getUserProfile(userId);
      if (userProfile != null) {
        final updatedEducation = List<Map<String, String>>.from(userProfile.educationHistory);
        if (index >= 0 && index < updatedEducation.length) {
          updatedEducation.removeAt(index);
          await updateUserProfile(userId, {'educationHistory': updatedEducation});
        }
      }
    } catch (e) {
      print('Error deleting education: $e');
      rethrow;
    }
  }
}
