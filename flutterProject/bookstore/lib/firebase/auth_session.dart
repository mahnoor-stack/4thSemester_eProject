import 'package:bookstore/screens/home_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AuthSession extends StatelessWidget {
  const AuthSession({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // 1. While Firebase Web reads IndexedDB storage
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // 2. User IS signed in (Persistence restored successfully)
        // Logged-in users can access the same HomeScreen,
        // with protected features available.
        if (snapshot.hasData && snapshot.data != null) {
          return const HomeScreen();
        }

        // 3. User IS NOT signed in
        // Guest users can also browse HomeScreen.
        // Authentication will be required when they try
        // to use protected features such as Cart, Wishlist,
        // Orders, Profile, etc.
        return const HomeScreen();
      },
    );
  }
}
