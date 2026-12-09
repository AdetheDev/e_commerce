import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:e_commerce_2/routes/app_routes.dart';
import 'package:e_commerce_2/utils/colors.dart';
import 'package:e_commerce_2/widgets/custom_button.dart';

// Static screen: the address is pre-filled and "Card" is always selected.
class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          'Checkout',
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
          _buildStepTitle('1', 'Delivery address'),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: _cardDecoration(),
            child: Column(
              children: [
                _buildField('Full name', 'Emily Johnson'),
                _buildField('Street address', '12 Admiralty Way, Lekki'),
                Row(
                  children: [
                    Expanded(child: _buildField('City', 'Lagos')),
                    const SizedBox(width: 12),
                    Expanded(child: _buildField('Phone', '0803 000 0000')),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _buildStepTitle('2', 'Payment method'),
          _buildPaymentOption('Card', selected: true),
          _buildPaymentOption('Bank transfer'),
          _buildPaymentOption('Pay on delivery'),
          const SizedBox(height: 20),
          _buildStepTitle('3', 'Order summary'),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: _cardDecoration(),
            child: Column(
              children: [
                _buildOrderLine('2×', 'Essence Mascara Lash Princess', '\$17.89'),
                _buildOrderLine('1×', 'Red Lipstick', '\$11.69'),
                _buildOrderLine('1×', 'Powder Canister', '\$13.49'),
                const Divider(height: 20),
                _buildTotalRow('Subtotal', '\$47.96'),
                _buildTotalRow('Discount', '-\$4.89', valueColor: AppColors.sale),
                _buildTotalRow('Shipping', '\$4.99'),
                const SizedBox(height: 4),
                _buildTotalRow('Total', '\$48.06', bold: true),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: CustomButton(
            buttonText: 'Place order · \$48.06',
            onTap: () => Get.offNamed(Routes.orderSuccess),
          ),
        ),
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

  Widget _buildStepTitle(String number, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: AppColors.primary,
            child: Text(
              number,
              style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildField(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 6),
          TextFormField(
            initialValue: value,
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFF94A3B8), width: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentOption(String title, {bool selected = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: selected ? AppColors.primary : AppColors.cardBorder,
          width: selected ? 1.5 : 1,
        ),
      ),
      child: Row(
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
          Icon(
            selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
            color: selected ? AppColors.primary : AppColors.lightCard,
          ),
        ],
      ),
    );
  }

  Widget _buildOrderLine(String qty, String title, String amount) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          SizedBox(
            width: 28,
            child: Text(qty, style: const TextStyle(color: AppColors.subtitle, fontWeight: FontWeight.w600)),
          ),
          Expanded(child: Text(title, style: const TextStyle(color: AppColors.primary))),
          Text(amount, style: const TextStyle(color: AppColors.primary)),
        ],
      ),
    );
  }

  Widget _buildTotalRow(String label, String value, {Color valueColor = AppColors.primary, bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: bold ? AppColors.primary : AppColors.subtitle,
              fontSize: bold ? 17 : 14,
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontSize: bold ? 17 : 14,
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
