import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../controllers/depo_controller.dart';

class StockSection extends GetView<DepoController> {
  const StockSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.stocks.isEmpty) {
        return const Padding(
          padding: EdgeInsets.all(16),
          child: Text("Belum ada stok.", textAlign: TextAlign.center),
        );
      }

      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: controller.stocks
              .map((stock) => Chip(
                    label: Text("${stock.itemName}: ${stock.quantity}"),
                    onDeleted: () => controller
                        .deleteStock(controller.stocks.indexOf(stock)),
                  ))
              .toList(),
        ),
      );
    });
  }
}
