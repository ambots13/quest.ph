import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:quest_ph_app/shell.dart';
import 'dart:developer';
import 'package:provider/provider.dart';
import 'package:quest_ph_app/providers/user_provider.dart';
import 'package:quest_ph_app/services/user_profile_service.dart';
import 'package:quest_ph_app/models/user_profile.dart';

class DevModeScreen extends StatefulWidget {
  const DevModeScreen({super.key});

  @override
  State<DevModeScreen> createState() => _DevModeScreenState();
}

class _DevModeScreenState extends State<DevModeScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final UserProfileService _userProfileService = UserProfileService();
  final TextEditingController _uidController = TextEditingController();
  String _message = '';
  UserRole _userRole = UserRole.freelancer; // Default role

  Future<void> _signInWithCustomToken() async {
    if (_uidController.text.isEmpty) {
      setState(() {
        _message = 'Please enter a UID';
      });
      return;
    }

    try {
      // 1. Get custom token from your backend
      const baseUrl = String.fromEnvironment('BASE_URL');
      final url = Uri.parse('$baseUrl/auth/custom-token');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'uid': _uidController.text}),
      );

      print('Backend response status code: ${response.statusCode}');
      print('Backend response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        String? token;
        try {
          final responseBody = json.decode(response.body);
          token = responseBody['token'];
          log('Custom token: $token', name: 'dev_mode_screen');
        } catch (e, stack) {
          print('Error parsing token from response: $e');
          print(stack);
          setState(() {
            _message = 'Error parsing token from response: $e';
          });
          return; // Stop execution if token parsing fails
        }

        if (token == null || token.isEmpty) {
          setState(() {
            _message = 'Backend did not return a valid token.';
          });
          return; // Stop execution if token is null or empty
        }

        // 2. Sign in with the custom token
        final userCredential = await _auth.signInWithCustomToken(token);
        final user = userCredential.user;

        if (user != null) {
          // 3. Create a user profile document
          print('Creating user with role: $_userRole');
          final newProfile = UserProfile(
            uid: user.uid,
            email: user.email ?? '${user.uid}@test.com',
            displayName: 'Test User ${user.uid}',
            userRole: _userRole,
            tagline: 'I am a test user',
            aboutMe: 'This is a test account created in dev mode.',
            skills: ['testing', 'flutter'],
            profilePictureUrl: null, // Initialize to null
            portfolioLink: '',
            experienceHistory: [],
            educationHistory: [],
            hourlyRate: 50,
            currency: 'USD',
            availability: 'Full-time',
          );
          await _userProfileService.createUserProfile(newProfile);
          Provider.of<UserProvider>(context, listen: false).setUserProfile(newProfile);
        }

        // Navigate to AppShell
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const AppShell()),
        );
      } else {
        setState(() {
          _message = 'Error getting custom token: ${response.body}';
        });
        print(_message);
      }
    } catch (e, stack) {
      print('Error signing in with custom token: $e');
      print(stack);
      setState(() {
        _message = 'Error signing in with custom token: $e';
      });
      log(
        'Error: $e',
        name: 'dev_mode_screen',
        error: e,
        stackTrace: stack,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dev Mode'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            TextField(
              controller: _uidController,
              decoration: const InputDecoration(
                labelText: 'Enter UID for Custom Token',
              ),
            ),
            const SizedBox(height: 20),
            SegmentedButton<UserRole>(
              segments: const <ButtonSegment<UserRole>>[
                ButtonSegment<UserRole>(
                    value: UserRole.freelancer, label: Text('Freelancer')),
                ButtonSegment<UserRole>(
                    value: UserRole.client, label: Text('Client')),
              ],
              selected: <UserRole>{_userRole},
              onSelectionChanged: (Set<UserRole> newSelection) {
                setState(() {
                  _userRole = newSelection.first;
                });
                print('Selected role: $_userRole');
              },
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _signInWithCustomToken,
              child: const Text('Sign In with Custom Token'),
            ),
            const SizedBox(height: 20),
            Text(_message),
          ],
        ),
      ),
    );
  }
}
