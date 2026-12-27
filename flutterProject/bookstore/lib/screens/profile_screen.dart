import 'package:bookstore/firebase/auth_service.dart';
import 'package:bookstore/screens/cart_screen.dart';
import 'package:bookstore/screens/change_password_screen.dart';
import 'package:bookstore/screens/home_screen.dart';
import 'package:bookstore/screens/order_screen.dart';
import 'package:bookstore/screens/setting_screen.dart';
import 'package:bookstore/screens/wishlist_screen.dart';
import 'package:bookstore/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:bookstore/widgets/bottombar.dart';
import 'package:bookstore/theme/app_textstyle.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final User? currentUser = FirebaseAuth.instance.currentUser;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final AuthService _authService = AuthService();

  // --- EDIT ADDRESS BOTTOM SHEET ---
  void _showEditAddressDialog(String currentAddress) {
    final addressController = TextEditingController(text: currentAddress);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Add new Address",
                style: AppTextStyles.heading2(context).copyWith(fontSize: 20),
              ),
              const SizedBox(height: 16),

              // Shipping Address Field
              TextField(
                controller: addressController,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: "Shipping Address",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.location_on_outlined),
                ),
              ),
              const SizedBox(height: 24),

              // Save Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () async {
                    Navigator.pop(context);
                    await _authService.updateAddress(
                      addressController.text.trim(),
                    );
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Address updated successfully!"),
                        ),
                      );
                    }
                  },
                  child: Text(
                    "Save Changes",
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // --- CHANGE PASSWORD ---
  void _navigateToChangePassword() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ChangePasswordScreen()),
    );
  }

  // --- FAQ & HELP CENTER MODAL ---
  void _showHelpCenter() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "FAQs & Help Center",
                  style: AppTextStyles.heading2(context).copyWith(fontSize: 20),
                ),
                const SizedBox(height: 16),
                ExpansionTile(
                  title: Text("How do I track my order?"),
                  children: [
                    Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Text(
                        "Go to Orders to view live order updates.",
                        style: AppTextStyles.bodyMuted(context),
                      ),
                    ),
                  ],
                ),
                ExpansionTile(
                  title: Text("What payment methods are supported?"),
                  children: [
                    Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Text(
                        "We accept Cash on Delivery only.",
                        style: AppTextStyles.bodyMuted(context),
                      ),
                    ),
                  ],
                ),
                ExpansionTile(
                  title: Text("How can I update my profile details?"),
                  children: [
                    Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Text(
                        "Tap the gear icon at the top right of the profile page to edit your details.",
                        style: AppTextStyles.bodyMuted(context),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return StreamBuilder<DocumentSnapshot>(
      stream: _db.collection('users').doc(currentUser!.uid).snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        Map<String, dynamic>? userData;
        if (snapshot.hasData && snapshot.data!.exists) {
          userData = snapshot.data!.data() as Map<String, dynamic>?;
        }

        final String name =
            userData?['name'] ?? currentUser?.displayName ?? "Bookstore Reader";
        final String email = currentUser?.email ?? "";
        final String address =
            userData?['address'] ?? "No shipping address added yet.";

        return Scaffold(
          appBar: AppBar(
            title: const Text("Profile"),
            centerTitle: true,
            elevation: 0,
            backgroundColor: Colors.transparent,
            actions: [
              // --- SETTINGS ICON OPENS EDIT PROFILE ---
              IconButton(
                icon: const Icon(Icons.settings_outlined),
                tooltip: "Edit Profile",
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SettingsScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 20.0,
              vertical: 12.0,
            ),
            child: Column(
              children: [
                // --- PROFILE HEADER ---
                Center(
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: theme.colorScheme.primary,
                            width: 2,
                          ),
                        ),
                        child: CircleAvatar(
                          radius: 42,
                          backgroundColor: theme.colorScheme.primary
                              .withOpacity(0.1),
                          child: Text(
                            name.isNotEmpty ? name[0].toUpperCase() : "U",
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        email,
                        style: TextStyle(
                          fontSize: 14,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                // --- HORIZONTAL ACTION BOXES (Orders, Wishlist, Cart) ---
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildSquareBox(
                      context,
                      icon: Icons.receipt_long_outlined,
                      label: "Orders",
                      onTap: () {
                        // Navigate to Orders Tab/Screen
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => OrderScreen(),
                          ),
                        );
                      },
                    ),
                    _buildSquareBox(
                      context,
                      icon: Icons.favorite_border_rounded,
                      label: "Wishlist",
                      onTap: () {
                        // Navigate to Wishlist Tab/Screen
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => WishlistScreen(),
                          ),
                        );
                      },
                    ),
                    _buildSquareBox(
                      context,
                      icon: Icons.shopping_cart_outlined,
                      label: "Cart",
                      onTap: () {
                        // Navigate to Cart Screen
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const CartScreen()),
                        );
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 32),

                // --- OPTIONS LIST ---
                Container(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: AppTheme.boxBorder(context),
                    boxShadow: AppTheme.boxShadow(context),
                  ),
                  child: Column(
                    children: [
                      // Edit Profile / Address Tile
                      _buildListTile(
                        icon: Icons.location_on_outlined,
                        title: "Shipping Address",
                        subtitle: address,
                        onTap: () => _showEditAddressDialog(address),
                      ),
                      const Divider(height: 1),

                      // Change Password Tile
                      _buildListTile(
                        icon: Icons.lock_outline_rounded,
                        title: "Change Password",
                        subtitle: "Update account security",
                        onTap: _navigateToChangePassword,
                      ),
                      const Divider(height: 1),

                      // FAQs & Help Center Tile
                      _buildListTile(
                        icon: Icons.help_outline_rounded,
                        title: "FAQs & Help Center",
                        subtitle: "Get support & answers",
                        onTap: _showHelpCenter,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                // --- LOGOUT BUTTON ---
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: theme.colorScheme.onPrimary,
                    elevation: 0,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    _authService.logout();
                    if (context.mounted) {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const HomeScreen(),
                        ),
                        (route) => false,
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Row(
                            children: [
                              Icon(Icons.info_outline, color: Colors.white),
                              SizedBox(width: 12),
                              Text("Logged out. You are now in Guest Mode."),
                            ],
                          ),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          duration: const Duration(seconds: 3),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text(
                    "Log Out",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: const BottomBar(currentIndex: 3),
        );
      },
    );
  }

  // Helper Widget: Creates the Square Action Boxes
  Widget _buildSquareBox(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 90,
        height: 90,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary.withOpacity(0.05),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.15),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 28, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  // Helper Widget: Creates list row tiles
  Widget _buildListTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: Theme.of(context).colorScheme.onSurface),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
      ),
      subtitle: Text(
        subtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          fontSize: 12,
        ),
      ),
      trailing: Icon(
        Icons.arrow_forward_ios_rounded,
        size: 16,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}
