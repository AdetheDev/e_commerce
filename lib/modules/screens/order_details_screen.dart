import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:e_commerce_2/utils/colors.dart';

// Static: always shows order SE-51-48213.
class OrderDetailsScreen extends StatelessWidget {
  const OrderDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          'Order #SE-51-48213',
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
          Container(
            padding: const EdgeInsets.all(16),
            decoration: _cardDecoration(),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Placed on', style: TextStyle(fontSize: 12, color: AppColors.subtitle)),
                      Text(
                        '02 Dec 2026, 12:34',
                        style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.processingBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Processing',
                    style: TextStyle(
                      color: AppColors.processing,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          _buildSectionTitle('Items (4)'),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: _cardDecoration(),
            child: Column(
              children: [
                _buildItem('Essence Mascara Lash Princess', 2, 9.99, AppColors.thumbPink),
                const Divider(height: 1),
                _buildItem('Red Lipstick', 1, 12.99, AppColors.thumbRose),
                const Divider(height: 1),
                _buildItem('Powder Canister', 1, 14.99, AppColors.thumbSand),
              ],
            ),
          ),
          _buildSectionTitle('Delivery & payment'),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: _cardDecoration(),
            child: const Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.location_on_outlined, color: AppColors.primary),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Emily Johnson\n12 Admiralty Way, Lekki, Lagos\n0803 000 0000',
                        style: TextStyle(color: AppColors.primary, height: 1.5),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.credit_card, color: AppColors.primary),
                    SizedBox(width: 12),
                    Text('Card', style: TextStyle(color: AppColors.primary)),
                  ],
                ),
              ],
            ),
          ),
          _buildSectionTitle('Payment summary'),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: _cardDecoration(),
            child: Column(
              children: [
                _buildSummaryRow('Subtotal', '\$47.96'),
                _buildSummaryRow('Discount', '-\$4.89', valueColor: AppColors.sale),
                _buildSummaryRow('Shipping', '\$4.99'),
                const Divider(height: 20),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.primary),
                    ),
                    Text(
                      '\$48.06',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppColors.cardBorder),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.bold,
          color: AppColors.primary,
        ),
      ),
    );
  }

  Widget _buildItem(String title, int qty, double price, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.image_outlined, size: 20, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.primary),
                ),
                Text(
                  '$qty × \$${price.toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 13, color: AppColors.subtitle),
                ),
              ],
            ),
          ),
          Text(
            '\$${(qty * price).toStringAsFixed(2)}',
            style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {Color valueColor = AppColors.primary}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.subtitle)),
          Text(value, style: TextStyle(color: valueColor)),
        ],
      ),
    );
  }
}
