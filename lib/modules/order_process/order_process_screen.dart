import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:e_commerce_2/modules/order_process/order_process_controller.dart';

class OrderProcessScreen extends GetView<OrderProcessController> {
  const OrderProcessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Touching the controller creates it, which starts the 5-second timer
    controller;
    return const Scaffold(
      body: SafeArea(
        child: Center(
          child: Text('Your order is being processed')
        ),
      ),
    );
  }
}