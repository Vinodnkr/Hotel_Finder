import 'package:flutter/material.dart';
import 'package:my_firebase_auth_app/models/user_model.dart';
import 'package:my_firebase_auth_app/view/homePage.dart';

class GoogleSignInScreen extends StatefulWidget {
  const GoogleSignInScreen({super.key});

  @override
  State<GoogleSignInScreen> createState() => _GoogleSignInScreenState();
}

class _GoogleSignInScreenState extends State<GoogleSignInScreen> {
  bool _isSigningIn = false;
  User? _user;

  Future<void> _handleGoogleSignIn() async {
    setState(() => _isSigningIn = true);

    // Simulate a sign-in delay
    await Future.delayed(const Duration(seconds: 1));

    // Mock sign-in success
    setState(() {
      _isSigningIn = false;
      _user = User(
        id: '12345',
        displayName: 'Demo User',
        email: 'demo.user@gmail.com',
        photoUrl: 'https://i.pravatar.cc/150?img=3',
      );
    });

    // Navigate to HomePage
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => HomePage(user: _user!),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.network(
              'https://developers.google.com/identity/images/g-logo.png',
              width: 80,
              height: 80,
              errorBuilder: (_, __, ___) =>
                  const Icon(Icons.account_circle, size: 80),
            ),
            const SizedBox(height: 20),
            const Text(
              'Sign in with Google',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              icon: const Icon(Icons.login),
              label: _isSigningIn
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Continue with Google'),
              onPressed: _isSigningIn ? null : _handleGoogleSignIn,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black87,
                elevation: 2,
                minimumSize: const Size(240, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
