// Screen for cancelled/rejected orders
import 'package:driver/constant/constant.dart';
import 'package:driver/model/order_model.dart';
import 'package:driver/services/api_service.dart';
import 'package:driver/utils/order_stream_adapter.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:developer';

class CancelledOrdersScreen extends StatelessWidget {
  const CancelledOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: ApiService.instance.getUserId(),
      builder: (context, userIdSnapshot) {
        if (!userIdSnapshot.hasData || userIdSnapshot.data == null) {
          return const Center(child: CircularProgressIndicator());
        }
        
        return StreamBuilder<List<OrderModel>>(
          stream: OrderStreamAdapter.getOrdersStream(
            driverId: userIdSnapshot.data!,
            statuses: [
              Constant.rideCanceled,
              Constant.rideRejected,
            ],
            useApi: true,
          ),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            
            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'.tr));
            }
            
            final orders = snapshot.data ?? [];
            
            if (orders.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.cancel, size: 64, color: Colors.grey[400]),
                    const SizedBox(height: 16),
                    Text(
                      'No cancelled rides'.tr,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              );
            }
            
            return ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: orders.length,
              itemBuilder: (context, index) {
                final order = orders[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.red,
                      child: const Icon(Icons.cancel, color: Colors.white),
                    ),
                    title: Text(
                      order.sourceLocationName ?? 'Pickup'.tr,
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          order.destinationLocationName ?? 'Destination'.tr,
                          style: GoogleFonts.poppins(fontSize: 12),
                        ),
                        if (order.createdDate != null)
                          Text(
                            '${order.createdDate!.day}/${order.createdDate!.month}/${order.createdDate!.year}',
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              color: Colors.grey[600],
                            ),
                          ),
                      ],
                    ),
                    trailing: Text(
                      order.status ?? '',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.red,
                      ),
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}


