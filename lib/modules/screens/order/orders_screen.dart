import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:e_commerce_2/routes/app_routes.dart';
import 'package:e_commerce_2/utils/colors.dart';
import 'package:e_commerce_2/modules/screens/order/order_controller.dart';


// The cart (Pending) followed by placed orders (Approved).
class OrdersScreen extends  StatelessWidget {
  OrdersScreen({super.key});

  final OrderController orderController = Get.find<OrderController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Orders',
          style: TextStyle(
            color: AppColors.primary,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Obx(() {
        // Reads the cart and the orders, so it rebuilds when either changes.
        final all = orderController.allOrders;
        if (all.isEmpty) return const _EmptyState();
        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: all.length,
          itemBuilder: (context, index) => _buildOrderCard(all[index]),
        );
      }),
    );
  }
  }

  Widget _buildOrderCard(Order order) {
    return GestureDetector(
      // passes this order to the details screen
      onTap: () => Get.toNamed(Routes.orderDetails, arguments: order),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      Text(order.dateLabel,
                          style: const TextStyle(fontSize: 13, color: AppColors.subtitle)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    // green when approved, amber while pending
                    color: order.isApproved ? AppColors.successBg : AppColors.processingBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    order.status,
                    style: TextStyle(
                        color: order.isApproved ? AppColors.success : AppColors.processing,
                        fontSize: 12,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                for (final url in order.thumbnails)
                  Container(
                    width: 44,
                    height: 44,
                    margin: const EdgeInsets.only(right: 8),
                    clipBehavior: Clip.antiAlias, // cuts the image to the rounded corners
                    decoration: BoxDecoration(
                      color: AppColors.productBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Image.network(
                      url,
                      fit: BoxFit.cover,
                      // shown if the image can't be downloaded (no internet, bad URL)
                      errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.image_outlined, size: 18, color: AppColors.primary),
                    ),
                  ),
              ],
            ),
            const Divider(height: 24),
            Row(
              children: [
                Text('${order.itemCount} items',
                    style: const TextStyle(color: AppColors.subtitle)),
                const Spacer(),
                Text(
                  '\$${order.total.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.chevron_right, color: AppColors.subtitle),
              ],
            ),
          ],
        ),
      ),
    );
  }

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 16),
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.shopping_cart, size: 72, color: AppColors.primary),
                  const SizedBox(height: 16),
                  Text('No items yet', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 8),
                  const Text('When you add items to your cart, they will appear here.',
                      style: TextStyle(color: AppColors.subtitle)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

