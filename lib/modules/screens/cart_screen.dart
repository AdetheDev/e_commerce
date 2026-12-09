import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:e_commerce_2/routes/app_routes.dart';
import 'package:e_commerce_2/utils/colors.dart';
import 'package:e_commerce_2/widgets/custom_button.dart';

// Static for now - items will come from a CartController once the cart is wired up.
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Cart (4)',
          style: TextStyle(
            color: AppColors.primary,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _buildCartItem(
                  title: 'Essence Mascara Lash Princess',
                  price: 8.94,
                  quantity: 2,
                  total: 17.89,
                  color: AppColors.thumbPink,
                ),
                _buildCartItem(
                  title: 'Red Lipstick',
                  price: 11.69,
                  quantity: 1,
                  total: 11.69,
                  color: AppColors.thumbRose,
                ),
                _buildCartItem(
                  title: 'Powder Canister',
                  price: 13.49,
                  quantity: 1,
                  total: 13.49,
                  color: AppColors.thumbSand,
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
            ),
            child: Column(
              children: [
                _buildSummaryRow('Subtotal', '\$47.96'),
                _buildSummaryRow('Discount', '-\$4.89', valueColor: AppColors.sale),
                _buildSummaryRow('Shipping', '\$4.99'),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Add \$6.93 more for free shipping',
                    style: TextStyle(fontSize: 12, color: AppColors.subtitle),
                  ),
                ),
                const Divider(height: 24),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary),
                    ),
                    Text(
                      '\$48.06',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                CustomButton(
                  buttonText: 'Proceed to checkout',
                  onTap: () => Get.toNamed(Routes.checkout),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCartItem({
    required String title,
    required double price,
    required int quantity,
    required double total,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.image_outlined, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const Icon(Icons.delete_outline, size: 20, color: AppColors.subtitle),
                  ],
                ),
                Text(
                  '\$${price.toStringAsFixed(2)} each',
                  style: const TextStyle(fontSize: 13, color: AppColors.subtitle),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.cardBorder),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.remove, size: 16),
                          const SizedBox(width: 14),
                          Text('$quantity', style: const TextStyle(fontWeight: FontWeight.w600)),
                          const SizedBox(width: 14),
                          const Icon(Icons.add, size: 16),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '\$${total.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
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

  Widget _buildSummaryRow(String label, String value, {Color valueColor = AppColors.primary}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.subtitle, fontSize: 14)),
          Text(
            value,
            style: TextStyle(color: valueColor, fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
