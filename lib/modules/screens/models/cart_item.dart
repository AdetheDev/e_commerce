import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CartItem {
  CartItem({
    required this.title,
    required this.price,
    required this.color,
    int quantity = 1,
  }) : quantity = quantity.obs;

  final String title;
  final double price;
  final Color color;

  // each tile watches its own quantity, so only that tile rebuilds on a tap
  final RxInt quantity;

  double get total => price * quantity.value;
}
