import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:galon/controllers/depo_controller.dart';
import 'package:galon/screens/profile/profile_screen.dart'; // import profil
import 'widgets/menu_card.dart';
import 'widgets/order_list.dart';
import 'widgets/promo_banner.dart';
import 'widgets/section_title.dart';
import 'widgets/stock_section.dart';

class HomeScreen extends GetView<DepoController> {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Depo Bancar"),
        actions: [
          Obx(() => IconButton(
                icon: Icon(controller.isDarkMode.value
                    ? Icons.light_mode
                    : Icons.dark_mode),
                onPressed: controller.toggleTheme,
              )),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              controller.fetchCatalog();
              controller.fetchCloudOrders();
              controller.loadStocks();
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.red),
            onPressed: controller.logout,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          controller.fetchCatalog();
          controller.fetchCloudOrders();
          controller.loadStocks();
        },
        child: CustomScrollView(
          slivers: [
            const SliverToBoxAdapter(child: PromoBanner()),

            const SliverToBoxAdapter(
              child: SectionTitle(title: "Most Popular Menu", withAction: true),
            ),

            // Catalog Grid
            Obx(() {
              if (controller.catalog.isEmpty) {
                return const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                );
              }
              return SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 14,
                      crossAxisSpacing: 14,
                      childAspectRatio: 0.72),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) =>
                        MenuCard(item: controller.catalog[index]),
                    childCount: controller.catalog.length,
                  ),
                ),
              );
            }),

            const SliverToBoxAdapter(child: SizedBox(height: 20)),

            const SliverToBoxAdapter(
                child: SectionTitle(title: "Gudang Lokal (Hive)")),
            const SliverToBoxAdapter(child: StockSection()),

            const SliverToBoxAdapter(
                child: SectionTitle(title: "Pesanan Cloud")),
            OrderList(),

            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
      bottomNavigationBar: Obx(
        () => BottomNavigationBar(
          currentIndex: controller.currentIndex.value,
          type: BottomNavigationBarType.fixed,
          onTap: (index) {
            controller.currentIndex.value = index;
            if (index == 3) {
              // Profile
              Get.to(() => ProfileScreen());
            }
          },
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
            BottomNavigationBarItem(
                icon: Icon(Icons.shopping_cart), label: "Orders"),
            BottomNavigationBarItem(icon: Icon(Icons.chat), label: "Chat"),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
          ],
        ),
      ),
    );
  }
}
