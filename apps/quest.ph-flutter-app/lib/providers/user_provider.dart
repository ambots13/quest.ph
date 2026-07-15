import 'package:flutter/material.dart';
import 'package:quest_ph_app/models/user_profile.dart';

enum UserRole {
  freelancer,
  client,
}

class UserProvider with ChangeNotifier {
  UserProfile? _userProfile;
  int _selectedIndex = 0;

  UserProfile? get userProfile => _userProfile;
  int get selectedIndex => _selectedIndex;

  UserRole get userRole => _userProfile?.userRole ?? UserRole.freelancer; // Default to freelancer if profile is null

  void setUserProfile(UserProfile profile) {
    _userProfile = profile;
    notifyListeners();
  }

  void clearUserProfile() {
    _userProfile = null;
    notifyListeners();
  }

  void setSelectedIndex(int index) {
    _selectedIndex = index;
    notifyListeners();
  }
}