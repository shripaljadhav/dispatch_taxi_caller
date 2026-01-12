// Combined screen for Accepted + Active orders (Ongoing)
// Reuses ActiveOrderScreen which already shows all ongoing orders
import 'package:driver/ui/home_screens/active_order_screen.dart';
import 'package:flutter/material.dart';

class OngoingOrdersScreen extends StatelessWidget {
  const OngoingOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Reuse ActiveOrderScreen which already handles all ongoing orders
    // (Driver Accepted, Driver Arrived, Ride Started, etc.)
    return ActiveOrderScreen();
  }
}
