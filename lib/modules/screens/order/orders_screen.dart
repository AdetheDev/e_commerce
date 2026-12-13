import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:e_commerce_2/routes/app_routes.dart';
import 'package:e_commerce_2/utils/colors.dart';
import 'package:e_commerce_2/modules/screens/cart/models/cart_item.dart';
import 'package:e_commerce_2/modules/screens/cart/cart_screen_controller.dart';


// Static list of orders until orders are saved after checkout.
class OrdersScreen extends  GetView<CartScreenController> {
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
      body: Obx(() {
        if (controller.items.isEmpty) return _EmptyState();
        ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // 1. Items currently in the cart (only when there are some)

            _buildOrderCard(
              orderId: 'SE-51-48213',
              date: '02 Dec 2026',
              status: 'Processing',
              statusColor: AppColors.processing,
              statusBg: AppColors.processingBg,
              thumbs: const [
                'https://cdn.dummyjson.com/product-images/beauty/essence-mascara-lash-princess/thumbnail.webp',
                'https://cdn.dummyjson.com/product-images/beauty/red-lipstick/thumbnail.webp',
                'https://cdn.dummyjson.com/product-images/beauty/powder-canister/thumbnail.webp',
              ],
              items: 4,
              total: '\$48.06',
            ),
            _buildOrderCard(
              orderId: 'DJ-12',
              date: '18 Nov 2026',
              status: 'Shipped',
              statusColor: AppColors.shipped,
              statusBg: AppColors.shippedBg,
              thumbs: const [
                'https://cdn.dummyjson.com/product-images/fragrances/calvin-klein-ck-one/thumbnail.webp',
                'https://cdn.dummyjson.com/product-images/fragrances/chanel-coco-noir-eau-de/thumbnail.webp',
              ],
              items: 3,
              total: '\$124.50',
            ),
            _buildOrderCard(
              orderId: 'DJ-7',
              date: '09 Nov 2026',
              status: 'Delivered',
              statusColor: AppColors.success,
              statusBg: AppColors.successBg,
              thumbs: const [
                'https://cdn.dummyjson.com/product-images/fragrances/gucci-bloom-eau-de/thumbnail.webp',
                'https://cdn.dummyjson.com/product-images/beauty/eyeshadow-palette-with-mirror/thumbnail.webp',
                'https://cdn.dummyjson.com/product-images/beauty/red-nail-polish/thumbnail.webp',
                'https://cdn.dummyjson.com/product-images/fragrances/dolce-shine-eau-de/thumbnail.webp',
              ],
              items: 6,
              total: '\$389.20',
            ),
          ],
        );
      })
    );
  }

  Widget _buildOrderCard({
    required String orderId,
    required String date,
    required String status,
    required Color statusColor,
    required Color statusBg,
    required List<String> thumbs,  //calls thumbnail images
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
                for (final url in thumbs)  // for loop that renders the thumbnail images after being called
                  Container(
                    width: 44,
                    height: 44,
                    margin: const EdgeInsets.only(right: 8),
                    clipBehavior: Clip.antiAlias,          // cuts the image to the rounded corners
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

Widget _buildPendingItem(CartItem item) {
  return ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Container(
      width: 44,
      height: 44,
      clipBehavior: Clip.antiAlias,          // cuts the image to the rounded corners
      decoration: BoxDecoration(
        color: AppColors.productBg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: item.thumbnail == null
          ? const Icon(Icons.image_outlined, size: 18, color: AppColors.primary)
          : Image.network(
        item.thumbnail!,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
        const Icon(Icons.image_outlined, size: 18, color: AppColors.primary),
      ),
    ),
    title: Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis),
    subtitle: Text('\$${item.total.toStringAsFixed(2)}',
        style: const TextStyle(color: AppColors.subtitle)),
    trailing: Text('x${item.quantity.value}',
        style: const TextStyle(fontWeight: FontWeight.w600)),
  );
}