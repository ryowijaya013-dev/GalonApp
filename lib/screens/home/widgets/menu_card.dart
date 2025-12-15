import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../controllers/depo_controller.dart';
import '../../../../data/models/galon_model.dart';
import 'package:cached_network_image/cached_network_image.dart';

class MenuCard extends StatelessWidget {
  final GalonModel item;
  const MenuCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showActionDialog(context),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.07),
                blurRadius: 5,
                offset: const Offset(0, 2))
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(12)),
                child: CachedNetworkImage(
                  imageUrl: item.image,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  placeholder: (c, u) => const Center(
                      child: CircularProgressIndicator(strokeWidth: 2)),
                  errorWidget: (c, u, e) =>
                      const Center(child: Icon(Icons.broken_image)),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text("Rp ${item.price}",
                      style: const TextStyle(
                          color: Colors.green, fontWeight: FontWeight.bold)),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  void _showActionDialog(BuildContext context) {
    Get.defaultDialog(
      title: item.name,
      content: Column(
        children: [
          ElevatedButton.icon(
            icon: const Icon(Icons.download),
            label: const Text("Tambah ke Stok (Lokal)"),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            onPressed: () {
              Get.back();
              _inputQtyDialog(context, true);
            },
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            icon: const Icon(Icons.upload),
            label: const Text("Input Pesanan (Cloud)"),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            onPressed: () {
              Get.back();
              _inputQtyDialog(context, false);
            },
          ),
        ],
      ),
    );
  }

  void _inputQtyDialog(BuildContext context, bool isLocal) {
    final qtyC = TextEditingController();
    final nameC = TextEditingController();
    final controller = Get.find<DepoController>();

    Get.defaultDialog(
      title: isLocal ? "Tambah Stok" : "Buat Pesanan",
      content: Column(
        children: [
          if (!isLocal)
            TextField(
                controller: nameC,
                decoration: const InputDecoration(labelText: "Nama Customer")),
          TextField(
              controller: qtyC,
              decoration: const InputDecoration(labelText: "Jumlah"),
              keyboardType: TextInputType.number),
        ],
      ),
      textConfirm: "PROSES",
      onConfirm: () {
        final qty = int.tryParse(qtyC.text) ?? 1;
        if (isLocal) {
          controller.addStock(item.name, qty);
        } else {
          final total = item.price * qty;
          final detail = "${item.name} x$qty";
          controller.addCloudOrder(
              nameC.text.isEmpty ? "Umum" : nameC.text, detail, total);
        }
        Get.back();
      },
    );
  }
}
