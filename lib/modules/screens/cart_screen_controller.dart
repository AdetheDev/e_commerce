import 'package:get/get.dart';

import 'package:e_commerce_2/modules/screens/models/cart_item.dart';
import 'package:e_commerce_2/utils/colors.dart';

class CartScreenController extends GetxController {
  static const double discountRate = 0.10;
  static const double shippingFee = 4.99;
  static const double freeShippingFrom = 50;

  // Example items until products can be added from the details screen.
  final List<CartItem> items = [
    CartItem(title: 'Essence Mascara Lash Princess', price: 8.94, quantity: 2, color: AppColors.thumbPink),
    CartItem(title: 'Red Lipstick', price: 11.69, color: AppColors.thumbRose),
    CartItem(title: 'Powder Canister', price: 13.49, color: AppColors.thumbSand),
  ];

  void increment(int index) => items[index].quantity.value++;

  void decrement(int index) {
    // the smallest quantity in the cart is 1
    if (items[index].quantity.value > 1) items[index].quantity.value--;
  }

  // These read every item's quantity, so an Obx that uses them
  // rebuilds whenever any tile changes.
  int get count => items.fold(0, (sum, item) => sum + item.quantity.value);
  double get subtotal => items.fold(0.0, (sum, item) => sum + item.total);
  double get discount => subtotal * discountRate;
  double get shipping => subtotal - discount >= freeShippingFrom ? 0 : shippingFee;
  double get total => subtotal - discount + shipping;

  double get amountToFreeShipping {
    final left = freeShippingFrom - (subtotal - discount);
    return left > 0 ? left : 0;
  }
}
