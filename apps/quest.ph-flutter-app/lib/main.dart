import 'package:flutter/material.dart';
import 'package:quest_ph_app/shell.dart';
import 'package:provider/provider.dart';
import 'package:quest_ph_app/providers/user_provider.dart';
import 'package:quest_ph_app/app_theme.dart'; // Import the new theme file
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:quest_ph_app/screens/profile_setup_screen.dart';
import 'package:quest_ph_app/services/user_profile_service.dart';
import 'firebase_options.dart';
import 'package:quest_ph_app/screens/email_verification_screen.dart';
import 'package:quest_ph_app/screens/dev_mode_screen.dart';
import 'dart:developer';
import 'package:quest_ph_app/models/user_profile.dart';

import 'package:google_sign_in/google_sign_in.dart';

const bool devMode = bool.fromEnvironment('DEV_MODE');

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(
    ChangeNotifierProvider(
      create: (context) => UserProvider(),
      child: const QuestPhApp(),
    ),
  );
}

class QuestPhApp extends StatelessWidget {
  const QuestPhApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'quest.ph',
      theme: AppTheme.lightTheme, // Use the centralized theme
      home: const AuthWrapper(),
      routes: {
        '/shell': (context) => const AppShell(),
        '/profile_setup': (context) => const ProfileSetupScreen(),
      },
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    if (devMode && FirebaseAuth.instance.currentUser == null) {
      return const DevModeScreen();
    }
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasData) {
          final user = snapshot.data!;
          if (user.emailVerified) {
            return const ProfileCheck();
          } else {
            return const EmailVerificationScreen();
          }
        } else {
          return const LoginPage();
        }
      },
    );
  }
}

class ProfileCheck extends StatelessWidget {
  const ProfileCheck({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser!.uid;
    final userProfileService = UserProfileService();
    final userProvider = Provider.of<UserProvider>(context, listen: true);

    return FutureBuilder<UserProfile?>(
      future: userProfileService.getUserProfile(userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final profile = snapshot.data;

        if (profile != null) {
          userProvider.setUserProfile(profile);
          return const AppShell();
        } else {
          return const ProfileSetupScreen();
        }
      },
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  bool _rememberMe = false;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  String? _errorMessage;
  bool _isSigningUp = false;
  late AnimationController _animationController;
  late Animation<Color?> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _glowAnimation = ColorTween(
      begin: Colors.transparent,
      end: Colors.red,
    ).animate(_animationController);

    _emailController.addListener(() {
      if (_errorMessage != null) {
        setState(() {
          _errorMessage = null;
        });
      }
      _animationController.reset();
    });
    _passwordController.addListener(() {
      if (_errorMessage != null) {
        setState(() {
          _errorMessage = null;
        });
      }
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;
    print('Login button pressed');
    try {
      final UserCredential userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text,
        password: _passwordController.text,
      );
      print('User logged in: ${userCredential.user!.uid}');
    } on FirebaseAuthException catch (e) {
      print('Login error: ${e.message}');
      if (e.code == 'invalid-email') {
        if (_errorMessage != null && _errorMessage!.contains('invalid-email')) {
          _animationController.repeat(reverse: true);
        }
      }
      setState(() {
        _errorMessage = e.message;
      });
    }
  }

  Future<void> _handleSignUp() async {
    if (!_formKey.currentState!.validate()) return;
    if (_passwordController.text != _confirmPasswordController.text) {
      setState(() {
        _errorMessage = 'Passwords do not match';
      });
      return;
    }
    print('Sign up button pressed');
    try {
      final UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailController.text,
        password: _passwordController.text,
      );
      print('User signed up: ${userCredential.user!.uid}');
      await userCredential.user!.sendEmailVerification();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Verification email sent! Please check your inbox.'),
          backgroundColor: Colors.green,
        ),
      );
    } on FirebaseAuthException catch (e) {
      print('Sign up error: ${e.message}');
      if (e.code == 'invalid-email') {
        if (_errorMessage != null && _errorMessage!.contains('invalid-email')) {
          _animationController.repeat(reverse: true);
        }
      }
      setState(() {
        _errorMessage = e.message;
      });
    }
  }

  Future<void> _handleGoogleSignIn() async {
    try {
      final GoogleSignIn googleSignIn = GoogleSignIn(
        clientId: '365339645761-s6akjpc91j7furqned134hd8defse70v.apps.googleusercontent.com',
      );
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
      if (googleUser == null) {
        // The user canceled the sign-in
        log('Google Sign-In canceled by user.');
        return;
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential = await FirebaseAuth.instance.signInWithCredential(credential);
      log('User signed in with Google: ${userCredential.user!.uid}');
    } on FirebaseAuthException catch (e, s) {
      log('FirebaseAuthException during Google Sign-In', error: e, stackTrace: s);
      setState(() {
        _errorMessage = e.message;
      });
    } catch (e, s) {
      log('Generic exception during Google Sign-In', error: e, stackTrace: s);
      setState(() {
        _errorMessage = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  'quest.ph',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  _isSigningUp ? 'Create an Account' : 'Welcome Back!',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 48),
                AnimatedBuilder(
                  animation: _glowAnimation,
                  builder: (context, child) {
                    return Container(
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: _glowAnimation.value ?? Colors.transparent,
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: child,
                    );
                  },
                  child: TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      border: InputBorder.none,
                    ),
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your email';
                      }
                      if (!RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}').hasMatch(value)) {
                        return 'Please enter a valid email';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordController,
                  decoration: const InputDecoration(
                    labelText: 'Password',
                  ),
                  obscureText: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                        return 'Please enter your password';
                    }
                    return null;
                  },
                ),
                if (_isSigningUp)
                  const SizedBox(height: 16),
                if (_isSigningUp)
                  TextFormField(
                    controller: _confirmPasswordController,
                    decoration: const InputDecoration(
                      labelText: 'Confirm Password',
                    ),
                    obscureText: true,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please confirm your password';
                      }
                      return null;
                    },
                  ),
                const SizedBox(height: 16), // Reduced space before remember me
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Checkbox(
                          value: _rememberMe,
                          onChanged: (bool? value) {
                            setState(() {
                              _rememberMe = value ?? false;
                            });
                          },
                        ),
                        Text(
                          'Remember Me',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                    TextButton(
                      onPressed: () {
                        // Handle forgot password
                      },
                      child: const Text('Forgot Password?'),
                    ),
                  ],
                ),
                if (_errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: Text(
                      _errorMessage!,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.error),
                      textAlign: TextAlign.center,
                    ),
                  ),
                const SizedBox(height: 24),
                if (_isSigningUp)
                  ElevatedButton(
                    onPressed: _handleSignUp,
                    child: const Text('Create Account'),
                  )
                else
                  ElevatedButton(
                    onPressed: _handleLogin,
                    child: const Text('Login'),
                  ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  icon: const Icon(Icons.login), // Or a Google icon
                  label: const Text('Sign in with Google'),
                  onPressed: _handleGoogleSignIn,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                  ),
                ),
                if (devMode)
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const DevModeScreen(),
                        ),
                      );
                    },
                    child: const Text('Dev Mode'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}