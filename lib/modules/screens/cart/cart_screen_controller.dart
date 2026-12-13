import 'package:get/get.dart';

import 'package:e_commerce_2/modules/screens/cart/models/cart_item.dart';
import 'package:e_commerce_2/modules/home/models/product_list_response.dart';

class CartScreenController extends GetxController {
  static const double discountRate = 0.10;
  static const double shippingFee = 4.99;
  static const double freeShippingFrom = 50;

  // Renders thumbnail images on cart screen

  final RxList<CartItem> items = <CartItem>[].obs;

  final selectedPaymentMethod = 'Card'.obs;

  void selectPaymentMethod(String method) {
    selectedPaymentMethod.value = method;
  }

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

  void addToCart(Products product, {required int quantity}) {
    final existing = items.firstWhereOrNull((item) => item.title == product.title);
    if (existing != null) {
      existing.quantity.value += quantity;
      return;
    }
    items.add(CartItem(
      title: product.title ?? 'Product',
      price: product.price?.toDouble() ?? 0,
      thumbnail: product.thumbnail,
      quantity: quantity,
    ));
  }
  void removeAt(int index) => items.removeAt(index);
}