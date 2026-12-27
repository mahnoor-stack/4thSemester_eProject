import 'package:bookstore/screens/order_screen.dart';
import 'package:bookstore/screens/profile_screen.dart';
import 'package:bookstore/screens/wishlist_screen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:bookstore/screens/home_screen.dart';
import 'package:bookstore/screens/protected_tab_placeholder_screen.dart';

class BottomBar extends StatelessWidget {
  final int currentIndex;

  const BottomBar({super.key, this.currentIndex = 0});

  void _onTabTapped(BuildContext context, int index) {
    if (index == currentIndex) return;

    final User? user = FirebaseAuth.instance.currentUser;
    Widget? destination;

    if (index == 0) {
      destination = const HomeScreen();
    } else if (index == 1) {
      destination = user != null && user.emailVerified
          ? const WishlistScreen()
          : const ProtectedTabPlaceholderScreen(
              title: "Your Wishlist is Empty",
              subtitle:
                  "Save your favorite books and manage custom reading tags by signing into an account.",
              icon: Icons.favorite_border_rounded,
            );
    } else if (index == 2) {
      destination = user != null && user.emailVerified
          ? const OrderScreen() // Your orders screen
          : const ProtectedTabPlaceholderScreen(
              title: "Track Your Orders",
              subtitle:
                  "Review shipping statuses, trace dynamic invoices, and view order histories.",
              icon: Icons.shopping_bag_outlined,
            );
    } else if (index == 3) {
      // Profile Tab: Protected
      destination = user != null && user.emailVerified
          ? const ProfileScreen()
          : const ProtectedTabPlaceholderScreen(
              title: "Profile & Settings",
              subtitle:
                  "Configure delivery addresses, security settings, and personal account details.",
              icon: Icons.person_outline_rounded,
            );
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => destination!),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: (index) => _onTabTapped(context, index),
      type: BottomNavigationBarType.fixed,
      selectedItemColor: theme.colorScheme.primary,
      unselectedItemColor: theme.colorScheme.onSurface.withOpacity(0.6),
      backgroundColor: theme.colorScheme.surface,
      elevation: 8,
      items: const [
        // --- HOME ---
        BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined),
          activeIcon: Icon(Icons.home_rounded),
          label: "Home",
        ),

        // --- WISHLIST ---
        BottomNavigationBarItem(
          icon: Icon(Icons.favorite_border_rounded),
          activeIcon: Icon(Icons.favorite_rounded),
          label: "Wishlist",
        ),

        // --- ORDERS ---
        BottomNavigationBarItem(
          icon: Icon(Icons.receipt_long_outlined),
          activeIcon: Icon(Icons.receipt_long_rounded),
          label: "Orders",
        ),

        // --- PROFILE ---
        BottomNavigationBarItem(
          icon: Icon(Icons.person_outline_rounded),
          activeIcon: Icon(Icons.person_rounded),
          label: "Profile",
        ),
      ],
    );
  }
}
