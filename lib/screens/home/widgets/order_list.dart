import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../controllers/depo_controller.dart';
import 'empty_state.dart';

class OrderList extends GetView<DepoController> {
  const OrderList({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: LinearProgressIndicator(),
          ),
        );
      }

      if (controller.cloudOrders.isEmpty) {
        return const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: EmptyStateBox(message: "Belum ada pesanan."),
          ),
        );
      }

      return SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final order = controller.cloudOrders[index];

              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.shopping_bag)),

                  // 🔥 FIX TITLE
                  title: Text(
                    order['customer_name'] ?? 'Tanpa Nama',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),

                  // 🔥 FIX SUBTITLE
                  subtitle: Text(
                    'Status: ${order['status']}\nTotal: Rp ${order['total']}',
                  ),

                  // 🔥 FIX DATE
                  trailing: Text(
                    (order['created_at'] ?? '').length >= 10
                        ? order['created_at']!.substring(0, 10)
                        : '-',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              );
            },
            childCount: controller.cloudOrders.length,
          ),
        ),
      );
    });
  }
}
