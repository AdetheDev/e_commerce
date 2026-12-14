import 'package:get/get.dart';
import 'package:flutter/widgets.dart';

import 'package:e_commerce_2/modules/screens/cart/models/cart_item.dart';
import 'package:e_commerce_2/modules/home/models/product_list_response.dart';
import 'package:e_commerce_2/data/services/local_notification_service.dart';
import 'package:e_commerce_2/utils/helpers/shared_preferences_helper.dart';

class CartScreenController extends GetxController {
  static const double discountRate = 0.10;
  static const double shippingFee = 4.99;
  static const double freeShippingFrom = 50;

  // Renders thumbnail images on cart screen
  final RxList<CartItem> items = <CartItem>[].obs;
  final selectedPaymentMethod = 'Card'.obs;
  final nameController = TextEditingController();
  final streetController = TextEditingController();
  final cityController = TextEditingController();
  final phoneController = TextEditingController();

  // Lets the checkout screen check every address field at once.
  final addressFormKey = GlobalKey<FormState>();

  final PreferencesHelper _prefs = Get.find<PreferencesHelper>();

  // Load the saved cart when the controller is created (app start / restart).
  @override
  void onInit() {
    super.onInit();
    items.assignAll([for (final json in _prefs.readCart()) CartItem.fromJson(json)]);
  }

  // Write the whole cart to storage. Called after every change below.
  void _save() => _prefs.saveCart([for (final item in items) item.toJson()]);

  void selectPaymentMethod(String method) {
    selectedPaymentMethod.value = method;
  }

  void increment(int index) {
    items[index].quantity.value++;
    _save();
  }

  void decrement(int index) {
    // the smallest quantity in the cart is 1
    if (items[index].quantity.value > 1) items[index].quantity.value--;
    _save();
  }

  // These read every item's quantity, so an Obx that uses them
  // rebuilds whenever any tile changes.
  int get count => items.fold(0, (sum, item) => sum + item.quantity.value);
  double get subtotal => items.fold(0.0, (sum, item) => sum + item.total);
  double get discount => subtotal * discountRate;
  double get shipping => subtotal - discount >= freeShippingFrom ? 0 : shippingFee;
  double get total => subtotal - discount + shipping;

  // The checkout fields joined into one line, saved on the order.
  String get deliveryAddress => [
        nameController.text,
        streetController.text,
        cityController.text,
        phoneController.text,
      ].map((s) => s.trim()).where((s) => s.isNotEmpty).join(', ');

  double get amountToFreeShipping {
    final left = freeShippingFrom - (subtotal - discount);
    return left > 0 ? left : 0;
  }

  void addToCart(Products product, {required int quantity}) {
    LocalNotificationService.instance
        .showAddedToCart(product.title ?? 'Product', quantity);

    final existing = items.firstWhereOrNull((item) => item.title == product.title);
    if (existing != null) {
      existing.quantity.value += quantity;
    } else {
      items.add(CartItem(
        title: product.title ?? 'Product',
        price: product.price?.toDouble() ?? 0,
        thumbnail: product.thumbnail,
        quantity: quantity,
      ));
    }
    _save();
  }

  void removeAt(int index) {
    items.removeAt(index);
    _save();
  }

  // Empties the cart and its saved copy (after an order is placed).
  void clear() {
    items.clear();
    _prefs.clearCart();
  }
}