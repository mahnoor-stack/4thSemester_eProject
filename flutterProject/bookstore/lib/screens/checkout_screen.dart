// Last step before an order: delivery details + summary + "Place Order".
//
// What happens when you press "Place Order":
//   1) the form is validated
//   2) OrderProvider sends the cart items to PHP (place_order.php)
//   3) PHP checks stock + real prices, creates the order, reduces stock
//   4) on success we empty the Firestore cart and open "My Orders"
import 'package:bookstore/providers/cart_provider.dart';
import 'package:bookstore/providers/order_provider.dart';
import 'package:bookstore/screens/order_screen.dart';
import 'package:bookstore/theme/app_colors.dart';
import 'package:bookstore/theme/app_textstyle.dart';
import 'package:bookstore/theme/app_theme.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();

  bool _placing = false; // true while we wait for the server

  @override
  void initState() {
    super.initState();
    _prefillFromProfile();
  }

  /// Fill name + address from the Firestore profile so the user types less.
  Future<void> _prefillFromProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      final data = doc.data();
      if (!mounted) return;
      _name.text = data?['name']?.toString() ?? user.displayName ?? '';
      _address.text = data?['address']?.toString() ?? '';
    } catch (_) {}
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    // 1) run every field's validator; stop if any shows an error
    if (!_formKey.currentState!.validate()) return;

    // 2) grab providers BEFORE the first await (the screen may be gone afterwards)
    final cart = context.read<CartProvider>();
    final orders = context.read<OrderProvider>();

    // 3) send to the server
    setState(() => _placing = true);
    final error = await orders.placeOrder(
      name: _name.text.trim(),
      phone: _phone.text.trim(),
      address: _address.text.trim(),
      cartItems: cart.items,
    );
    if (!mounted) return;
    setState(() => _placing = false);

    // 4) failure: show the server's message, KEEP the cart
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: AppColors.danger),
      );
      return;
    }

    // 5) success: the order is saved in MySQL, so the cart has done its job
    await cart.clearCart();
    if (!mounted) return;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        icon: const Icon(
          Icons.check_circle_rounded,
          color: AppColors.success,
          size: 64,
        ),
        title: const Text("Order Placed!"),
        content: const Text(
          "Thank you! Pay in cash when your books arrive. You can follow your order in the Orders tab.",
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("View My Orders"),
          ),
        ],
      ),
    );
    if (!mounted) return;

    // remove Checkout + Cart from the back stack and show the Orders tab
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const OrderScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cart = context.watch<CartProvider>(); // rebuild if the cart changes

    return Scaffold(
      appBar: AppBar(title: const Text("Checkout"), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _heading(context, "Delivery Details"),
              _field(
                _name,
                "Full name",
                Icons.person_outline,
                (v) =>
                    (v == null || v.trim().isEmpty) ? "Name is required" : null,
              ),
              const SizedBox(height: 14),
              _field(
                _phone,
                "Phone number",
                Icons.phone_outlined,
                (v) {
                  final digits = (v ?? '').replaceAll(
                    RegExp(r'\D'),
                    '',
                  ); // keep digits only
                  return digits.length < 10
                      ? "Enter a valid phone number"
                      : null;
                },
                keyboard: TextInputType.phone,
              ),
              const SizedBox(height: 14),
              _field(
                _address,
                "Shipping address",
                Icons.location_on_outlined,
                (v) => (v == null || v.trim().length < 8)
                    ? "Enter your full address"
                    : null,
                lines: 3,
              ),
              const SizedBox(height: 24),

              _heading(context, "Payment Method"),
              // Only one option for now, so it is a fixed info box (not a selector).
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: theme.colorScheme.primary,
                    width: 2,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.payments_outlined,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Cash on Delivery",
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text("Pay in cash when the books arrive"),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.check_circle_rounded,
                      color: theme.colorScheme.primary,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              _heading(context, "Order Summary"),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: AppTheme.boxBorder(context),
                ),
                child: Column(
                  children: [
                    ...cart.items.map((i) {
                      final qty = (i['quantity'] as num?)?.toInt() ?? 1;
                      final price = (i['price'] as num?)?.toDouble() ?? 0;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                "${i['title']}  x$qty",
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Text("Rs.${(price * qty).toStringAsFixed(0)}"),
                          ],
                        ),
                      );
                    }),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Total", style: AppTextStyles.bodyMain(context)),
                        Text(
                          "Rs.${cart.totalPrice.toStringAsFixed(0)}",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: theme.colorScheme.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _placing ? null : _placeOrder, // null = disabled
                  child: _placing
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.5),
                        )
                      : Text(
                          "Place Order · Rs.${cart.totalPrice.toStringAsFixed(0)}",
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _heading(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(
      text,
      style: AppTextStyles.heading2(context).copyWith(fontSize: 18),
    ),
  );

  Widget _field(
    TextEditingController c,
    String label,
    IconData icon,
    String? Function(String?) validator, {
    TextInputType? keyboard,
    int lines = 1,
  }) {
    return TextFormField(
      controller: c,
      validator: validator,
      keyboardType: keyboard,
      maxLines: lines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
