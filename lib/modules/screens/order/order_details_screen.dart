import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:e_commerce_2/utils/colors.dart';
import 'package:e_commerce_2/modules/screens/order/order_controller.dart';


class OrderDetailsScreen extends StatelessWidget {
  const OrderDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // The order tapped in the Orders tab or on the success screen.
    // Falls back to the newest order if nothing was passed.
    final Order? order = Get.arguments ?? Get.find<OrderController>().latest;
    if (order == null) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios),
            onPressed: () => Get.back(),
          ),
        ),
        body: const Center(child: Text('No order selected')),
      );
    }
    String money(double v) => '\$${v.toStringAsFixed(2)}';

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Get.back(),
        ),
        title: Text(
          order.title,
          style: const TextStyle(
            color: AppColors.primary,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Date + status
          Container(
            padding: const EdgeInsets.all(16),
            decoration: _cardDecoration(),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Placed on',
                          style: TextStyle(fontSize: 12, color: AppColors.subtitle)),
                      Text(
                        order.dateTimeLabel,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, color: AppColors.primary),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: order.isApproved ? AppColors.successBg : AppColors.processingBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    order.status,
                    style: TextStyle(
                      color: order.isApproved ? AppColors.success : AppColors.processing,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // The products that were in the cart
          _buildSectionTitle('Items (${order.itemCount})'),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: _cardDecoration(),
            child: Column(
              children: [
                for (final item in order.items)
                  _buildItem(item.title, item.quantity.value, item.price, item.thumbnail),
              ],
            ),
          ),

          // Address typed at checkout + payment method chosen
          _buildSectionTitle('Delivery & payment'),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: _cardDecoration(),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.location_on_outlined, color: AppColors.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        order.address.isEmpty ? 'No address entered' : order.address,
                        style: const TextStyle(color: AppColors.primary, height: 1.5),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.credit_card, color: AppColors.primary),
                    const SizedBox(width: 12),
                    Text(order.paymentMethod,
                        style: const TextStyle(color: AppColors.primary)),
                  ],
                ),
              ],
            ),
          ),

          // Money
          _buildSectionTitle('Payment summary'),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: _cardDecoration(),
            child: Column(
                children: [
                _buildSummaryRow('Subtotal', money(order.subtotal)),
            _buildSummaryRow('Discount', '-${money(order.discount)}',
                valueColor: AppColors.sale),
            _buildSummaryRow(
                'Shipping', order.shipping == 0 ? 'Free' : money(order.shipping)),
            const Divider(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total',
                  style: TextStyle(
                      fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.primary),
                ),
                Text(
                  money(order.total),
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary),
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

  Widget _buildItem(String title, int qty, double price, String? thumbnail) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            clipBehavior: Clip.antiAlias,          // cuts the image to the rounded corners
            decoration: BoxDecoration(
              color: AppColors.productBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: thumbnail == null
                ? const Icon(Icons.image_outlined, size: 20, color: AppColors.primary)
                : Image.network(
              thumbnail,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
              const Icon(Icons.image_outlined, size: 20, color: AppColors.primary),
            ),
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
