import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:e_commerce_2/routes/app_routes.dart';
import 'package:e_commerce_2/utils/colors.dart';
import 'package:e_commerce_2/widgets/custom_button.dart';
import 'package:e_commerce_2/modules/screens/cart/cart_screen_controller.dart';
import 'package:e_commerce_2/modules/screens/cart/models/cart_item.dart';


class CartScreen extends GetView<CartScreenController> {
  const CartScreen({super.key});

  String _money(double value) => '\$${value.toStringAsFixed(2)}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Obx(
          () => Text(
            'My Cart (${controller.items.length})', // number of tiles, not total quantity
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
      body: Obx(() {
        if (controller.items.isEmpty) return _EmptyState();
        return Column(
          children: [
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: controller.items.length,
                itemBuilder: (context, index) =>
                    _buildCartItem(controller.items[index], index),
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
                  Obx(
                        () =>
                        Column(
                          children: [
                            _buildSummaryRow('Subtotal', _money(
                                controller.subtotal)),
                            _buildSummaryRow('Discount', '-${_money(
                                controller.discount)}', valueColor: AppColors
                                .sale),
                            _buildSummaryRow(
                              'Shipping',
                              controller.shipping == 0 ? 'Free' : _money(
                                  controller.shipping),
                            ),
                            if (controller.amountToFreeShipping > 0)
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  'Add ${_money(controller
                                      .amountToFreeShipping)} more for free shipping',
                                  style: const TextStyle(
                                      fontSize: 12, color: AppColors.subtitle),
                                ),
                              ),
                            const Divider(height: 24),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Total',
                                  style: TextStyle(fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary),
                                ),
                                Text(
                                  _money(controller.total),
                                  style: const TextStyle(fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary),
                                ),
                              ],
                            ),
                          ],
                        ),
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
        );
      }),
    );
  }


  Widget _buildCartItem(CartItem item, int index) {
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
              color: AppColors.productBg,
              borderRadius: BorderRadius.circular(20),
              // calling thumbnail images defined in cart controller to render the images in cart screen
                image: item.thumbnail == null
                  ? null
                  : DecorationImage(
                image: NetworkImage(item.thumbnail!),
                fit: BoxFit.cover,
              ),
            ),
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
                        item.title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => controller.removeAt(index),
                      child: const Icon(Icons.delete_outline,
                          size: 20, color: AppColors.subtitle),
                    ),
                  ],
                ),
                Text(
                  '${_money(item.price)} each',
                  style: const TextStyle(fontSize: 13, color: AppColors.subtitle),
                ),
                const SizedBox(height: 8),
                // Obx here: a tap rebuilds only this row (quantity and line price)
                Obx(
                  () => Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.cardBorder),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            _buildQuantityButton(
                              Icons.remove,
                              // greyed out at 1, the lowest quantity
                              enabled: item.quantity.value > 1,
                              onTap: () => controller.decrement(index),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${item.quantity.value}',
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(width: 8),
                            _buildQuantityButton(
                              Icons.add,
                              onTap: () => controller.increment(index),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Text(
                        _money(item.total),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuantityButton(IconData icon, {required VoidCallback onTap, bool enabled = true}) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(
          icon,
          size: 16,
          color: enabled ? AppColors.primary : AppColors.cardBorder,
        ),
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
              //mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.shopping_cart, size: 72, color: AppColors.primary),
                const SizedBox(height: 16),
                Text('No items yet', style: theme.textTheme.titleLarge),
                const SizedBox(height: 8),
                const Text('When you add items to your cart,',
                    style: TextStyle(color: AppColors.subtitle)),
                const Text('they will appear here.',
                    style: TextStyle(color: AppColors.subtitle))
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
}
