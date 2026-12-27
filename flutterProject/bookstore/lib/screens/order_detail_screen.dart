// One order in detail: delivery TRACKING TIMELINE, items, payment info, address, cancel button.
// The status is changed by the admin in the dashboard; pull down here to refresh it.
import 'package:bookstore/modals/order.dart';
import 'package:bookstore/providers/order_provider.dart';
import 'package:bookstore/theme/app_colors.dart';
import 'package:bookstore/theme/app_textstyle.dart';
import 'package:bookstore/theme/app_theme.dart';
import 'package:bookstore/utils/order_status.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class OrderDetailScreen extends StatelessWidget {
  final int orderId;
  const OrderDetailScreen({super.key, required this.orderId});

  Future<void> _cancel(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Cancel this order?"),
        content: const Text(
          "The books will be returned to stock. This cannot be undone.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("Keep order"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              "Cancel order",
              style: TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final error = await context.read<OrderProvider>().cancelOrder(orderId);
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error ?? "Order cancelled.")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text("Order #$orderId"), centerTitle: true),
      body: Consumer<OrderProvider>(
        builder: (context, op, _) {
          BookOrder? o;
          for (final x in op.orders) {
            if (x.orderId == orderId) o = x;
          }
          if (o == null) return const Center(child: Text("Order not found"));
          final order = o;

          return RefreshIndicator(
            onRefresh: op.fetchOrders,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _card(context, [
                  Text(
                    "Delivery Status",
                    style: AppTextStyles.heading2(
                      context,
                    ).copyWith(fontSize: 18),
                  ),
                  const SizedBox(height: 14),
                  order.isCancelled
                      ? _cancelledBanner(context)
                      : _timeline(context, order),
                ]),
                const SizedBox(height: 16),
                _card(context, [
                  Text(
                    "Items",
                    style: AppTextStyles.heading2(
                      context,
                    ).copyWith(fontSize: 18),
                  ),
                  const SizedBox(height: 10),
                  ...order.items.map(
                    (i) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: Image.network(
                              i.coverImage,
                              width: 44,
                              height: 62,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const SizedBox(
                                width: 44,
                                height: 62,
                                child: Icon(Icons.book),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  i.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.bodyMain(
                                    context,
                                  ).copyWith(fontSize: 14),
                                ),
                                Text(
                                  "Qty ${i.quantity} × Rs.${i.price.toStringAsFixed(0)}",
                                  style: AppTextStyles.bodyMuted(context),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            "Rs.${(i.price * i.quantity).toStringAsFixed(0)}",
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Total", style: AppTextStyles.bodyMain(context)),
                      Text(
                        "Rs.${order.totalAmount.toStringAsFixed(0)}",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ]),
                const SizedBox(height: 16),
                _card(context, [
                  _info(
                    context,
                    Icons.payments_outlined,
                    "Payment",
                    "Cash on Delivery (${order.paymentStatus})",
                  ),
                  const SizedBox(height: 12),
                  _info(
                    context,
                    Icons.location_on_outlined,
                    "Ship to",
                    order.shippingAddress,
                  ),
                  const SizedBox(height: 12),
                  _info(context, Icons.phone_outlined, "Phone", order.phone),
                  const SizedBox(height: 12),
                  _info(
                    context,
                    Icons.event_outlined,
                    "Placed on",
                    order.dateOnly,
                  ),
                ]),
                if (order.canCancel) ...[
                  const SizedBox(height: 20),
                  OutlinedButton.icon(
                    onPressed: () => _cancel(context),
                    icon: const Icon(
                      Icons.cancel_outlined,
                      color: AppColors.danger,
                    ),
                    label: const Text(
                      "Cancel Order",
                      style: TextStyle(color: AppColors.danger),
                    ),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 48),
                      side: const BorderSide(color: AppColors.danger),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _card(BuildContext context, List<Widget> children) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: AppTheme.boxBorder(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _info(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyles.caption(context).copyWith(fontSize: 12),
              ),
              Text(
                value,
                style: AppTextStyles.bodyMain(context).copyWith(fontSize: 14),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _cancelledBanner(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.danger.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.cancel_outlined, color: AppColors.danger),
          const SizedBox(width: 10),
          Expanded(child: Text(orderStatusHelp('Cancelled'))),
        ],
      ),
    );
  }

  /// Vertical timeline: Pending -> Processing -> Shipped -> Delivered.
  /// Steps up to the current one are filled with colour.
  Widget _timeline(BuildContext context, BookOrder order) {
    final theme = Theme.of(context);
    final current = order.stepIndex;

    return Column(
      children: List.generate(BookOrder.steps.length, (i) {
        final step = BookOrder.steps[i];
        final done = i <= current;
        final isLast = i == BookOrder.steps.length - 1;
        final color = done
            ? orderStatusColor(step)
            : theme.colorScheme.secondary.withOpacity(0.3);

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Column(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: done ? color : Colors.transparent,
                      shape: BoxShape.circle,
                      border: Border.all(color: color, width: 2),
                    ),
                    child: Icon(
                      orderStatusIcon(step),
                      size: 18,
                      color: done ? Colors.white : color,
                    ),
                  ),
                  if (!isLast)
                    Expanded(
                      child: Container(
                        width: 3,
                        color: i < current
                            ? orderStatusColor(BookOrder.steps[i + 1])
                            : theme.colorScheme.secondary.withOpacity(0.3),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        step,
                        style: AppTextStyles.bodyMain(context).copyWith(
                          fontSize: 15,
                          color: done
                              ? theme.colorScheme.onSurface
                              : theme.colorScheme.secondary,
                        ),
                      ),
                      Text(
                        orderStatusHelp(step),
                        style: AppTextStyles.bodyMuted(context),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
