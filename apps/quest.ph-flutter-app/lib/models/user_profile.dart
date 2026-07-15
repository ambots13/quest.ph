import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:quest_ph_app/providers/user_provider.dart';

UserRole _userRoleFromString(String? role) {
  if (role == 'client') {
    return UserRole.client;
  } else {
    return UserRole.freelancer;
  }
}

class UserProfile {
  final String uid;
  final String displayName;
  final String email;
  final String tagline;
  final String aboutMe;
  final List<String> skills;
  final String? profilePictureUrl; // Made nullable
  final String portfolioLink;
  final List<Map<String, String>> experienceHistory;
  final List<Map<String, String>> educationHistory;
  final double hourlyRate;
  final String currency;
  final String availability;
  final UserRole userRole;
  final int numberOfProjects;
    final int jobsPosted; // New field
    final DateTime? createdAt;
    final DateTime? updatedAt;
    final bool isAdmin; // New field
  
    UserProfile({
      required this.uid,
      required this.displayName,
      required this.email,
      required this.tagline,
      required this.aboutMe,
      required this.skills,
      this.profilePictureUrl, // Made nullable in constructor
      required this.portfolioLink,
      required this.experienceHistory,
      required this.educationHistory,
      required this.hourlyRate,
      required this.currency,
      required this.availability,
      required this.userRole,
      this.numberOfProjects = 0,
      this.jobsPosted = 0, // Initialize with a default value
      this.createdAt,
      this.updatedAt,
      this.isAdmin = false,
    });
  
    factory UserProfile.fromFirestore(DocumentSnapshot doc) {
      final data = doc.data() as Map<String, dynamic>;
      return UserProfile(
        uid: doc.id,
        displayName: data['displayName'] ?? '',
        email: data['email'] ?? '',
        tagline: data['tagline'] ?? '',
        aboutMe: data['aboutMe'] ?? '',
        skills: List<String>.from(data['skills'] ?? []),
        profilePictureUrl: data['profilePictureUrl'] as String?, // Handled nullable
        portfolioLink: data['portfolioLink'] ?? '',
        experienceHistory: List<Map<String, String>>.from(data['experienceHistory']?.map((item) => Map<String, String>.from(item)) ?? []),
        educationHistory: List<Map<String, String>>.from(data['educationHistory']?.map((item) => Map<String, String>.from(item)) ?? []),
        hourlyRate: (data['hourlyRate'] as num?)?.toDouble() ?? 0.0,
        currency: data['currency'] ?? 'USD',
        availability: data['availability'] ?? 'Unavailable',
        userRole: _userRoleFromString(data['userRole']),
        numberOfProjects: (data['numberOfProjects'] as num?)?.toInt() ?? 0,
        jobsPosted: (data['jobsPosted'] as num?)?.toInt() ?? 0, // New field
        createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
        updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
        isAdmin: data['isAdmin'] ?? false,
      );
    }
  
    Map<String, dynamic> toFirestore() {
      return {
        'uid': uid,
        'displayName': displayName,
        'email': email,
        'tagline': tagline,
        'aboutMe': aboutMe,
        'skills': skills,
        'profilePictureUrl': profilePictureUrl, // Already handles null naturally
        'portfolioLink': portfolioLink,
        'experienceHistory': experienceHistory,
        'educationHistory': educationHistory,
        'hourlyRate': hourlyRate,
        'currency': currency,
        'availability': availability,
        'userRole': userRole.name,
        'numberOfProjects': numberOfProjects,
        'jobsPosted': jobsPosted, // New field
        'createdAt': createdAt == null ? FieldValue.serverTimestamp() : createdAt,
        'updatedAt': FieldValue.serverTimestamp(),
        'isAdmin': isAdmin,
      };
    }
  
    factory UserProfile.fromJson(Map<String, dynamic> json) {
      return UserProfile(
        uid: json['uid'] ?? '',
        displayName: json['displayName'] ?? '',
        email: json['email'] ?? '',
        tagline: json['tagline'] ?? '',
        aboutMe: json['aboutMe'] ?? '',
        skills: List<String>.from(json['skills'] ?? []),
        profilePictureUrl: json['profilePictureUrl'] as String?, // Handled nullable
        portfolioLink: json['portfolioLink'] ?? '',
        experienceHistory: List<Map<String, String>>.from(json['experienceHistory']?.map((item) => Map<String, String>.from(item)) ?? []),
        educationHistory: List<Map<String, String>>.from(json['educationHistory']?.map((item) => Map<String, String>.from(item)) ?? []),
        hourlyRate: (json['hourlyRate'] as num?)?.toDouble() ?? 0.0,
        currency: json['currency'] ?? 'USD',
        availability: json['availability'] ?? 'Unavailable',
        userRole: _userRoleFromString(json['userRole']),
        numberOfProjects: (json['numberOfProjects'] as num?)?.toInt() ?? 0,
        jobsPosted: (json['jobsPosted'] as num?)?.toInt() ?? 0, // New field
        createdAt: (json['createdAt'] is Timestamp) ? (json['createdAt'] as Timestamp).toDate() : null,
        updatedAt: (json['updatedAt'] is Timestamp) ? (json['updatedAt'] as Timestamp).toDate() : null,
        isAdmin: json['isAdmin'] ?? false,
      );
    }
  }
  