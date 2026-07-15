import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class EmailVerificationScreen extends StatefulWidget {
  const EmailVerificationScreen({super.key});

  @override
  State<EmailVerificationScreen> createState() => _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  bool _isSendingVerification = false;
  bool _isResendingEnabled = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _checkEmailVerified();
  }

  Future<void> _checkEmailVerified() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await user.reload();
      if (user.emailVerified) {
        if (mounted) {
          Navigator.of(context).pop(); // Go back to the previous screen (AppShell)
        }
      }
    }
  }

  Future<void> _sendVerificationEmail() async {
    setState(() {
      _isSendingVerification = true;
      _errorMessage = null;
    });
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await user.sendEmailVerification();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Verification email sent!'),
              backgroundColor: Colors.green,
            ),
          );
        }
        setState(() {
          _isResendingEnabled = false; // Disable resend for a short period
        });
        Future.delayed(const Duration(seconds: 30), () {
          if (mounted) {
            setState(() {
              _isResendingEnabled = true;
            });
          }
        });
      }
    } on FirebaseAuthException catch (e) {
      setState(() {
        _errorMessage = e.message;
      });
    } finally {
      setState(() {
        _isSendingVerification = false;
      });
    }
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verify Your Email'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.email,
                size: 100,
                color: Colors.blue,
              ),
              const SizedBox(height: 20),
              const Text(
                'Please verify your email address.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              const Text(
                'A verification email has been sent to your address. Please check your inbox (and spam folder) and click the link to verify your account.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 30),
              if (_errorMessage != null)
                Text(
                  _errorMessage!,
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _isSendingVerification || !_isResendingEnabled
                    ? null
                    : _sendVerificationEmail,
                child: _isSendingVerification
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Resend Verification Email'),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: _logout,
                child: const Text('Log Out'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}