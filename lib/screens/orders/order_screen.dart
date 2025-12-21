import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:galon/controllers/depo_controller.dart';

class OrderScreen extends GetView<DepoController> {
  const OrderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pesanan'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            controller.currentIndex.value = 0;
            Get.back();
          },
        ),
      ),

      /// PROSES SEMUA PESANAN
      floatingActionButton: FloatingActionButton.extended(
        onPressed: controller.processAllOrders,
        label: const Text('Proses Semua'),
        icon: const Icon(Icons.shopping_cart_checkout),
        backgroundColor: Colors.blueAccent,
      ),

      body: RefreshIndicator(
        onRefresh: controller.fetchCloudOrders,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: _CloudOrderSection(),
        ),
      ),
    );
  }
}

/* ===============================
   PESANAN CLOUD (SUPABASE ONLY)
   =============================== */
class _CloudOrderSection extends GetView<DepoController> {
  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.cloudOrders.isEmpty) {
        return const Center(
          child: Text(
            'Belum ada pesanan',
            style: TextStyle(color: Colors.grey),
          ),
        );
      }

      return ListView.builder(
        itemCount: controller.cloudOrders.length,
        itemBuilder: (context, index) {
          final order = controller.cloudOrders[index];

          final id = order['id'];
          final customer = order['customer_name'] ?? 'Customer';
          final status = order['status'] ?? 'Baru';
          final total = order['total'] ?? '0';
          final date = order['created_at'] != null
              ? order['created_at']!.substring(0, 10)
              : '';

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: const Icon(Icons.shopping_bag, color: Colors.blue),
              title: Text(customer),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Status: $status'),
                  if (date.isNotEmpty) Text(date),
                ],
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Rp $total',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      Get.defaultDialog(
                        title: "Hapus Pesanan?",
                        middleText:
                            "Pesanan ini akan dihapus permanen dari cloud.",
                        textConfirm: "Hapus",
                        textCancel: "Batal",
                        confirmTextColor: Colors.white,
                        buttonColor: Colors.red,
                        onConfirm: () {
                          if (id != null) {
                            controller.deleteCloudOrder(id);
                            Get.back();
                          }
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      );
    });
  }
}
