import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:toastification/toastification.dart';

import 'package:e_commerce_2/routes/app_routes.dart';
import 'package:e_commerce_2/utils/colors.dart';
import 'package:e_commerce_2/widgets/custom_button.dart';
import 'package:e_commerce_2/modules/screens/cart/cart_screen_controller.dart';
import 'package:e_commerce_2/utils/helpers/helper_function.dart';
import 'order/order_controller.dart';

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen ({super.key});

  String _money(double value) => '\$${value.toStringAsFixed(2)}';

  @override
  Widget build(BuildContext context) {
    final CartScreenController controller = Get.find<CartScreenController>();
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
            // Form groups the four fields so they can be validated together.
            child: Form(
              key: controller.addressFormKey,
              child: Column(
              children: [
                _buildTextField(
                  controller: controller.nameController,
                  hintText: 'Full name',
                  prefixIcon: Icons.person_outline,
                ),
                const SizedBox(height: 12),
                _buildTextField(
                  controller: controller.streetController,
                  hintText: 'Street address',
                  prefixIcon: Icons.location_on_outlined,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildTextField(
                        controller: controller.cityController,
                        hintText: 'City',
                        prefixIcon: Icons.location_city_outlined,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildTextField(
                        controller: controller.phoneController,
                        hintText: 'Phone',
                        prefixIcon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                      ),
                    ),
                  ],
                ),
              ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          _buildStepTitle('2', 'Payment method'),
          Obx(() {
            final current = controller.selectedPaymentMethod.value;
            return Column(
              children: [
                _buildPaymentOption(
                  'Card',
                  selected: current == 'Card',
                  onTap: () => controller.selectPaymentMethod('Card'),
                ),
                _buildPaymentOption(
                  'Bank transfer',
                  selected: current == 'Bank transfer',
                  onTap: () => controller.selectPaymentMethod('Bank transfer'),
                ),
                _buildPaymentOption(
                  'Pay on delivery',
                  selected: current == 'Pay on delivery',
                  onTap: () => controller.selectPaymentMethod('Pay on delivery'),
                ),
              ],
            );
          }),
          const SizedBox(height: 20),
          _buildStepTitle('3', 'Order summary'),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: _cardDecoration(),
            child: Column(
              children: [
                Obx(() => Column(
                  children: [
                    for(final item in controller.items)
                      _buildOrderLine(
                        '${item.quantity.value}x',
                        item.title,
                        _money(item.total)
                      )
                  ]
                )),
                const Divider(height: 20),
                Obx(
                      () => Column(
                    children: [
                      _buildSummaryRow('Subtotal', _money(controller.subtotal)),
                      _buildSummaryRow('Discount', '-${_money(controller.discount)}', valueColor: AppColors.sale),
                      _buildSummaryRow(
                        'Shipping',
                        controller.shipping == 0 ? 'Free' : _money(controller.shipping),
                      ),
                      if (controller.amountToFreeShipping > 0)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Add ${_money(controller.amountToFreeShipping)} more for free shipping',
                            style: const TextStyle(fontSize: 12, color: AppColors.subtitle),
                          ),
                        ),
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary),
                          ),
                          Text(
                            _money(controller.total),
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      CustomButton(
                        buttonText: 'Place order · ${_money(controller.total)}',
                        onTap: () {
                          if (controller.items.isEmpty) return;           // nothing to order
                          // validate() runs every field's validator and shows the
                          // red messages; it returns false if any field is empty.
                          if (!controller.addressFormKey.currentState!.validate()) {
                            showSnackBar(
                              title: 'Delivery address missing',
                              message: 'Please fill in your delivery address to place the order.',
                              type: ToastificationType.error,
                            );
                            return;                                       // stay on checkout
                          }
                          Get.find<OrderController>().placeOrder(controller);
                          Get.offNamed(Routes.orderProcess);
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      /*bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: CustomButton(
            buttonText: 'Place order · \$48.06',
            onTap: () => Get.offNamed(Routes.orderSuccess),
          ),
        ),
      ),*/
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

  Widget _buildTextField({
    TextEditingController? controller,
    required String hintText,
    required IconData prefixIcon,
    TextInputType keyboardType = TextInputType.text,
    TextCapitalization textCapitalization = TextCapitalization.none,
    bool obscureText = false,
    Widget? suffixIcon,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      obscureText: obscureText,
      // Every field is required unless a different validator is passed in.
      validator: validator ??
          (value) => (value == null || value.trim().isEmpty) ? '$hintText is required' : null,
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon: Icon(prefixIcon,
            size: 17),
        suffixIcon: suffixIcon,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
    );

  }

  Widget _buildPaymentOption(String title, {bool selected = false, VoidCallback? onTap,}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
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
          ),
        ),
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


