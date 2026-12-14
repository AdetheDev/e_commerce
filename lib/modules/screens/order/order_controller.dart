import 'package:get/get.dart';

import 'package:e_commerce_2/modules/screens/cart/models/cart_item.dart';
import 'package:e_commerce_2/modules/screens/cart/cart_screen_controller.dart';
import 'package:e_commerce_2/utils/helpers/shared_preferences_helper.dart';

// One placed order: a copy of the cart at the moment "Place order" was tapped.
class Order {
  Order({
    required this.id,
    required this.placedAt,
    required this.items,
    required this.paymentMethod,
    required this.address,
    required this.subtotal,
    required this.discount,
    required this.shipping,
    required this.total,
    this.status = 'Approved',
  });

  final String id;
  final DateTime placedAt;
  final List<CartItem> items;
  final double total;
  final String status;
  final String paymentMethod;
  final String address;
  final double subtotal;
  final double discount;
  final double shipping;


  Map<String, dynamic> toJson() => {
        'id': id,
        'placedAt': placedAt.toIso8601String(), // dates are saved as text
        'items': [for (final item in items) item.toJson()],
        'paymentMethod': paymentMethod,
        'address': address,
        'subtotal': subtotal,
        'discount': discount,
        'shipping': shipping,
        'total': total,
        'status': status,
      };

  factory Order.fromJson(Map<String, dynamic> json) => Order(
        id: json['id'] as String,
        placedAt: DateTime.parse(json['placedAt'] as String),
        items: [
          for (final item in json['items'] as List)
            CartItem.fromJson(item as Map<String, dynamic>),
        ],
        paymentMethod: json['paymentMethod'] as String,
        address: json['address'] as String,
        subtotal: (json['subtotal'] as num).toDouble(),
        discount: (json['discount'] as num).toDouble(),
        shipping: (json['shipping'] as num).toDouble(),
        total: (json['total'] as num).toDouble(),
        status: json['status'] as String,
      );

  // Pending = still in the cart. Approved = "Place order" was tapped.
  bool get isApproved => status == 'Approved';

  // "Order #SE-12345", or "Your cart" for the pending one
  String get title => isApproved ? 'Order #$id' : 'Your cart';

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity.value);

  List<String> get thumbnails =>
      [for (final item in items) if (item.thumbnail != null) item.thumbnail!];

  // "02 Dec 2026"
  String get dateLabel {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${placedAt.day.toString().padLeft(2, '0')} '
        '${months[placedAt.month - 1]} ${placedAt.year}';
  }

  String get dateTimeLabel {
    final hour = placedAt.hour.toString().padLeft(2, '0');
    final minute = placedAt.minute.toString().padLeft(2, '0');
    return '$dateLabel, $hour:$minute';
  }
}

// orders holds only APPROVED orders; they are created only by placeOrder().
class OrderController extends GetxController {
  final RxList<Order> orders = <Order>[].obs;
  Order? get latest => orders.isEmpty ? null : orders.first;

  final PreferencesHelper _prefs = Get.find<PreferencesHelper>();

  // Load the saved orders when the app starts.
  @override
  void onInit() {
    super.onInit();
    orders.assignAll([for (final json in _prefs.readOrders()) Order.fromJson(json)]);
  }

  // The cart shown as a "Pending" order. Built from the live cart every time
  // it is read, so it always matches the cart. null when the cart is empty.
  Order? get pendingOrder {
    if (!Get.isRegistered<CartScreenController>()) return null;
    final cart = Get.find<CartScreenController>();
    if (cart.items.isEmpty) return null;
    return Order(
      id: 'Processing',
      placedAt: DateTime.now(),
      items: cart.items,
      paymentMethod: cart.selectedPaymentMethod.value,
      address: cart.deliveryAddress,
      subtotal: cart.subtotal,
      discount: cart.discount,
      shipping: cart.shipping,
      total: cart.total,
      status: 'Pending',
    );
  }

  // What the Orders tab lists: the pending cart first, then approved orders.
  List<Order> get allOrders {
    final pending = pendingOrder;
    return [?pending, ...orders]; // ?pending: added only if not null
  }

  Order placeOrder(CartScreenController cart) {
    final order = Order(
      id: 'SE-${DateTime.now().millisecondsSinceEpoch % 100000}',
      placedAt: DateTime.now(),
      items: [
        // copies, so changing the cart later doesn't change this order
        for (final item in cart.items)
          CartItem(
            title: item.title,
            price: item.price,
            thumbnail: item.thumbnail,
            quantity: item.quantity.value,

          ),
      ],
      paymentMethod: cart.selectedPaymentMethod.value,
      address: cart.deliveryAddress,
      subtotal: cart.subtotal,
      discount: cart.discount,
      shipping: cart.shipping,
      total: cart.total,
    );
    orders.insert(0, order); // newest first
    _prefs.saveOrders([for (final o in orders) o.toJson()]);
    cart.clear();            // cart (and its saved copy) is empty after ordering
    return order;
  }
}