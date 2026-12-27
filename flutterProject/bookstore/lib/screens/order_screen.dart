// "Orders" tab: the customer's order history. Pull down to refresh and see new status updates.
import 'package:bookstore/modals/order.dart';
import 'package:bookstore/providers/order_provider.dart';
import 'package:bookstore/screens/order_detail_screen.dart';
import 'package:bookstore/theme/app_textstyle.dart';
import 'package:bookstore/theme/app_theme.dart';
import 'package:bookstore/utils/order_status.dart';
import 'package:bookstore/widgets/bottombar.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrderProvider>().fetchOrders();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Orders"),
        centerTitle: true,
        automaticallyImplyLeading:
            false, // No back arrow,because it's a tab, not a sub-page.
      ),
      body: Consumer<OrderProvider>(
        builder: (context, op, _) {
          if (op.isLoading && op.orders.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          return RefreshIndicator(
            onRefresh: op.fetchOrders,
            child: op.orders.isEmpty
                ? ListView(
                    // ListView is needed so pull-to-refresh also works when empty
                    children: [
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.25,
                      ),
                      Icon(
                        Icons.receipt_long_outlined,
                        size: 72,
                        color: theme.colorScheme.secondary,
                      ),
                      const SizedBox(height: 12),
                      Center(
                        child: Text(
                          "No orders yet",
                          style: AppTextStyles.heading2(context),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Center(
                        child: Text(
                          "Your placed orders will appear here.",
                          style: AppTextStyles.bodyMuted(context),
                        ),
                      ),
                    ],
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: op.orders.length,
                    itemBuilder: (context, i) =>
                        _orderCard(context, op.orders[i]),
                  ),
          );
        },
      ),
      bottomNavigationBar: const BottomBar(currentIndex: 2),
    );
  }

  Widget _orderCard(BuildContext context, BookOrder o) {
    final theme = Theme.of(context);
    final color = orderStatusColor(o.status);

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => OrderDetailScreen(orderId: o.orderId),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: AppTheme.boxBorder(context),
          boxShadow: AppTheme.boxShadow(context),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Order #${o.orderId}",
                  style: AppTextStyles.bodyMain(context),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    o.status,
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              "Placed on ${o.dateOnly}",
              style: AppTextStyles.bodyMuted(context),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 56,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: o.items
                    .map(
                      (i) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Image.network(
                            i.coverImage,
                            width: 40,
                            height: 56,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const SizedBox(
                              width: 40,
                              height: 56,
                              child: Icon(Icons.book),
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "${o.totalCopies} item(s)",
                  style: AppTextStyles.bodyMuted(context),
                ),
                Text(
                  "Rs.${o.totalAmount.toStringAsFixed(0)}",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
