import 'package:bookstore/providers/cart_provider.dart';
import 'package:bookstore/screens/cart_screen.dart';
import 'package:bookstore/theme/app_colors.dart';
import 'package:bookstore/theme/app_textstyle.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class Appbar extends StatelessWidget implements PreferredSizeWidget {
  const Appbar({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppBar(
      title: Row(
        children: [
          // Your Logo Image on the left
          Image.asset(
            'assets/images/logo3.png',
            height: 40,
            width: 40,
            fit: BoxFit.contain,
          ),
          const SizedBox(width: 10),
          // Welcome Text
          Expanded(
            child: StreamBuilder<User?>(
              stream: FirebaseAuth.instance.authStateChanges(),
              builder: (context, authSnapshot) {
                final user = authSnapshot.data;

                // Guest User
                if (user == null) {
                  return Text(
                    "Welcome to Bookstore",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.heading2(context).copyWith(
                      fontSize: 16,
                      color: theme.colorScheme.onSurface,
                    ),
                  );
                }

                // Logged In User
                return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                  stream: FirebaseFirestore.instance
                      .collection("users")
                      .doc(user.uid)
                      .snapshots(),
                  builder: (context, snapshot) {
                    String userName = "";

                    if (snapshot.hasData && snapshot.data!.data() != null) {
                      userName = snapshot.data!.data()!["name"] ?? "";
                    }

                    if (userName.isEmpty && user.displayName != null) {
                      userName = user.displayName!;
                    }

                    return Text(
                      "Welcome, $userName",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.heading2(context).copyWith(
                        fontSize: 16,
                        color: theme.colorScheme.onSurface,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      actions: [
        // Cart Icon with Notification Badge
        Consumer<CartProvider>(
          builder: (context, cart, child) {
            return Stack(
              alignment: Alignment.center,
              children: [
                IconButton(
                  icon: Icon(
                    Icons.shopping_cart_outlined,
                    // color: isDark ? AppColors.darkDark : AppColors.darkLight,
                    color: theme.colorScheme.onSurface,
                  ),
                  onPressed: () {
                    // Reset unread notification count
                    cart.clearUnreadBadge();

                    // Open Cart Screen
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const CartScreen()),
                    );
                  },
                ),
                // Display Badge counter if unreadCount > 0
                if (cart.unreadCount > 0)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: AppColors.danger,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${cart.unreadCount}',
                        style: AppTextStyles.notification(context),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        // const SizedBox(width: 8),
      ],
    );
  }

  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
