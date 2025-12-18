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
       
      // 👇 UPDATE: Tombol Proses (Menghapus semua order cloud + Notif)
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Memanggil fungsi baru untuk memproses & mengosongkan order
          controller.processAllOrders();
        },
        label: const Text('Pesanan Diproses'),
        icon: const Icon(Icons.shopping_cart_checkout),
        backgroundColor: Colors.blueAccent,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          controller.loadStocks();
          await controller.fetchCloudOrders();
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: const [
            // Bagian Gudang Lokal (Sekarang ada tombol hapus)
            _LocalWarehouseSection(),
            SizedBox(height: 24),
            // Bagian Pesanan Cloud (Sudah ada tombol hapus)
            _CloudOrderSection(),
            SizedBox(height: 80),
          ],
        ),
      ),
    );
  }
}

/* ===============================
   GUDANG LOKAL (HIVE) - UPDATE DELETE
   =============================== */
class _LocalWarehouseSection extends GetView<DepoController> {
  const _LocalWarehouseSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Gudang Lokal (Hive)',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Obx(() {
          if (controller.stocks.isEmpty) {
            return const Text(
              'Stok masih kosong',
              style: TextStyle(color: Colors.grey),
            );
          }

          // 👇 UPDATE: Gunakan asMap().entries agar dapat index untuk hapus
          return Column(
            children: controller.stocks.asMap().entries.map((entry) {
              int index = entry.key;
              var stock = entry.value;

              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: const Icon(Icons.inventory_2, color: Colors.orange),
                  title: Text(stock.itemName),
                  // Menampilkan Qty dan Tombol Hapus berdampingan
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Qty: ${stock.quantity}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 8),
                      // Tombol Hapus Stok Lokal
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.grey),
                        onPressed: () {
                          // Panggil fungsi hapus di controller
                          controller.deleteStock(index);
                        },
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          );
        }),
      ],
    );
  }
}

/* ===============================
   PESANAN CLOUD (SUPABASE)
   =============================== */
class _CloudOrderSection extends GetView<DepoController> {
  const _CloudOrderSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Pesanan Cloud',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.cloudOrders.isEmpty) {
            return const Text(
              'Belum ada pesanan',
              style: TextStyle(color: Colors.grey),
            );
          }

          return Column(
            children: controller.cloudOrders.map((order) {
              final id = order['id'];
              final customer = order['customer_name']?.toString() ?? 'Customer';
              final status = order['status']?.toString() ?? 'Unknown';
              final total = order['total'] ?? 0;
              final date = order['created_at']?.toString().substring(0, 10);

              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: const Icon(Icons.shopping_bag, color: Colors.blue),
                  title: Text(customer),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Status: $status'),
                      if (date != null) Text(date),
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
                      // Tombol Hapus Pesanan Cloud
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          Get.defaultDialog(
                            title: "Hapus Pesanan?",
                            middleText:
                                "Data ini akan dihapus permanen dari cloud.",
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
            }).toList(),
          );
        }),
      ],
    );
  }
}
