import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CartItem {
  CartItem({
    required this.title,
    required this.price,
    this.color,
    this.thumbnail,
    int quantity = 1,
  }) : quantity = quantity.obs;

  final String title;
  final double price;
  final Color? color;
  final String? thumbnail;

  // each tile watches its own quantity, so only that tile rebuilds on a tap
  final RxInt quantity;

  double get total => price * quantity.value;

  // Saving: storage only holds text, so the item becomes a JSON map.
  Map<String, dynamic> toJson() => {
        'title': title,
        'price': price,
        'thumbnail': thumbnail,
        'quantity': quantity.value,
      };

  // Loading: rebuild the item from that map.
  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
        title: json['title'] as String,
        price: (json['price'] as num).toDouble(),
        thumbnail: json['thumbnail'] as String?,
        quantity: json['quantity'] as int,
      );
}
