import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:e_commerce_2/routes/app_routes.dart';
import 'package:e_commerce_2/utils/colors.dart';

// Static list of orders until orders are saved after checkout.
class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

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
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildOrderCard(
            orderId: 'SE-51-48213',
            date: '02 Dec 2026',
            status: 'Processing',
            statusColor: AppColors.processing,
            statusBg: AppColors.processingBg,
            thumbs: const [AppColors.thumbPink, AppColors.thumbRose, AppColors.thumbSand],
            items: 4,
            total: '\$48.06',
          ),
          _buildOrderCard(
            orderId: 'DJ-12',
            date: '18 Nov 2026',
            status: 'Shipped',
            statusColor: AppColors.shipped,
            statusBg: AppColors.shippedBg,
            thumbs: const [AppColors.thumbBlue, AppColors.thumbLilac],
            items: 3,
            total: '\$124.50',
          ),
          _buildOrderCard(
            orderId: 'DJ-7',
            date: '09 Nov 2026',
            status: 'Delivered',
            statusColor: AppColors.success,
            statusBg: AppColors.successBg,
            thumbs: const [AppColors.thumbGreen, AppColors.thumbSand, AppColors.thumbBlue, AppColors.thumbPink],
            items: 6,
            total: '\$389.20',
          ),
          const SizedBox(height: 4),
          const Center(
            child: Text(
              'Newest first',
              style: TextStyle(fontSize: 12, color: AppColors.subtitle),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard({
    required String orderId,
    required String date,
    required String status,
    required Color statusColor,
    required Color statusBg,
    required List<Color> thumbs,
    required int items,
    required String total,
  }) {
    return GestureDetector(
      onTap: () => Get.toNamed(Routes.orderDetails),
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
                        'Order #$orderId',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      Text(date, style: const TextStyle(fontSize: 13, color: AppColors.subtitle)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(color: statusColor, fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                for (final color in thumbs)
                  Container(
                    width: 44,
                    height: 44,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.image_outlined, size: 18, color: AppColors.primary),
                  ),
              ],
            ),
            const Divider(height: 24),
            Row(
              children: [
                Text('$items items', style: const TextStyle(color: AppColors.subtitle)),
                const Spacer(),
                Text(
                  total,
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
}
