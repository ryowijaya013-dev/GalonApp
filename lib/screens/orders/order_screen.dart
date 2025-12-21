import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:galon/controllers/depo_controller.dart';

class OrderScreen extends GetView<DepoController> {
  const OrderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = controller.isDarkMode.value;

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF121212) : const Color(0xFFF3F4F6),
      appBar: AppBar(
        title: const Text('Keranjang Pesanan'),
        elevation: 0,
        backgroundColor:
            isDark ? const Color(0xFF121212) : const Color(0xFFF3F4F6),
        foregroundColor: isDark ? Colors.white : Colors.black,
      ),
      body: Stack(
        children: [
          /// LIST ORDER
          Obx(() {
            if (controller.isLoading.value) {
              return const Center(child: CircularProgressIndicator());
            }

            if (controller.cloudOrders.isEmpty) {
              return const Center(child: Text('Belum ada pesanan'));
            }

            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 150),
              itemCount: controller.cloudOrders.length,
              itemBuilder: (context, index) {
                final order = controller.cloudOrders[index];

                return Obx(() {
                  final isSelected = controller.isSelected(order['id']);

                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: isSelected ? Colors.green : Colors.transparent,
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        )
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        /// CHECKBOX
                        InkWell(
                          onTap: () => controller.toggleOrderSelection(order),
                          child: AnimatedCheck(isChecked: isSelected),
                        ),
                        const SizedBox(width: 12),

                        /// FOTO PRODUK
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: _ProductImage(
                            imageUrl: order['image'],
                          ),
                        ),
                        const SizedBox(width: 12),

                        /// INFO
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                order['product_name'] ?? 'Galon 19L',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: isDark ? Colors.white : Colors.black,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Customer: ${order['customer_name'] ?? '-'}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  _badge(
                                    'x${order['qty'] ?? 1}',
                                    Colors.blue,
                                  ),
                                  const SizedBox(width: 8),
                                  _badge(
                                    'Menunggu',
                                    Colors.orange,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Rp ${order['total']}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),

                        /// DELETE
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () =>
                              controller.deleteCloudOrder(order['id']),
                        ),
                      ],
                    ),
                  );
                });
              },
            );
          }),

          /// TOTAL BAR
          Obx(() {
            if (controller.selectedOrders.isEmpty) {
              return const SizedBox();
            }
            return Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _TotalBar(),
            );
          }),
        ],
      ),
    );
  }
}

////////////////////////////////////////////////////////////
/// TOTAL BAR
////////////////////////////////////////////////////////////
class _TotalBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final controller = Get.find<DepoController>();

    final total = controller.selectedTotal;
    final discount = (total * 0.1).toInt();
    final finalTotal = total - discount;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 12),
        ],
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Voucher: DISKON10 (-10%)",
                  style: TextStyle(color: Colors.green),
                ),
                const SizedBox(height: 4),
                Text(
                  "Total: Rp $finalTotal",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              padding: const EdgeInsets.symmetric(
                horizontal: 22,
                vertical: 14,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: () => _showProcessSheet(context),
            child: const Text("Proses"),
          ),
        ],
      ),
    );
  }

  void _showProcessSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => const _ProcessSheet(),
    );
  }
}

////////////////////////////////////////////////////////////
/// PROCESS SHEET (TIDAK DIUBAH)
////////////////////////////////////////////////////////////
class _ProcessSheet extends StatelessWidget {
  const _ProcessSheet();

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<DepoController>();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 30),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.local_shipping, size: 48, color: Colors.green),
          const SizedBox(height: 12),
          const Text(
            "Proses Pesanan?",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            "Pesanan akan dikirim ke kurir dan dihapus dari daftar",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Get.back(),
                  child: const Text("Batal"),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                  onPressed: () async {
                    Get.back();
                    await controller.processSelectedOrders();
                  },
                  child: const Text("Ya, Proses"),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

////////////////////////////////////////////////////////////
/// IMAGE WIDGET
////////////////////////////////////////////////////////////
class _ProductImage extends StatelessWidget {
  final String? imageUrl;
  const _ProductImage({this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      width: 64,
      color: Colors.grey[200],
      child: imageUrl == null || imageUrl!.isEmpty
          ? const Icon(Icons.water_drop, color: Colors.blue, size: 32)
          : Image.network(
              imageUrl!,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const Icon(Icons.broken_image),
            ),
    );
  }
}

////////////////////////////////////////////////////////////
/// BADGE
////////////////////////////////////////////////////////////
Widget _badge(String text, Color color) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: color.withOpacity(0.15),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      text,
      style: TextStyle(
        color: color,
        fontSize: 11,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

////////////////////////////////////////////////////////////
/// ANIMATED CHECK
////////////////////////////////////////////////////////////
class AnimatedCheck extends StatelessWidget {
  final bool isChecked;
  const AnimatedCheck({super.key, required this.isChecked});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      height: 28,
      width: 28,
      decoration: BoxDecoration(
        color: isChecked ? Colors.green : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isChecked ? Colors.green : Colors.grey,
          width: 2,
        ),
      ),
      child: AnimatedScale(
        scale: isChecked ? 1 : 0,
        duration: const Duration(milliseconds: 160),
        child: const Icon(Icons.check, color: Colors.white, size: 18),
      ),
    );
  }
}
