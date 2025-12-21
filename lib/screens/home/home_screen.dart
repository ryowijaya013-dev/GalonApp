import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:galon/controllers/depo_controller.dart';
import 'package:galon/screens/profile/profile_screen.dart';
import 'package:galon/screens/orders/order_screen.dart';
import 'package:galon/screens/profile/profile_home_screen.dart';

import 'widgets/menu_card.dart';
import 'widgets/promo_banner.dart';
import 'widgets/section_title.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DepoController controller = Get.find();

  @override
  void initState() {
    super.initState();

    /// 🔔 HANDLE ARGUMENT NOTIF (SEKALI)
    final args = Get.arguments;
    if (args is int) {
      controller.currentIndex.value = args;
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeContent(),
      const OrderScreen(),
      const Center(child: Text("Chat belum tersedia")),
      const ProfileHomeScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Depo Bancar"),
        actions: [
          Obx(
            () => IconButton(
              icon: Icon(
                controller.isDarkMode.value
                    ? Icons.light_mode
                    : Icons.dark_mode,
              ),
              onPressed: controller.toggleTheme,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: controller.fetchCatalog,
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.red),
            onPressed: controller.logout,
          ),
        ],
      ),
      body: Obx(
        () => IndexedStack(
          index: controller.currentIndex.value,
          children: pages,
        ),
      ),
      bottomNavigationBar: Obx(
        () => BottomNavigationBar(
          currentIndex: controller.currentIndex.value,
          type: BottomNavigationBarType.fixed,
          onTap: (index) {
            controller.currentIndex.value = index;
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

class HomeContent extends StatelessWidget {
  HomeContent({super.key});

  final DepoController controller = Get.find<DepoController>();

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        controller.fetchCatalog();
      },
      child: CustomScrollView(
        slivers: [
          /// 🎯 Promo
          const SliverToBoxAdapter(
            child: PromoBanner(),
          ),

          /// 📦 Title
          const SliverToBoxAdapter(
            child: SectionTitle(
              title: "Most Popular Menu",
              withAction: true,
            ),
          ),

          /// 🧃 Catalog
          Obx(() {
            if (controller.catalog.isEmpty) {
              return const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(24),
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
                  childAspectRatio: 0.72,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    return MenuCard(
                      item: controller.catalog[index],
                    );
                  },
                  childCount: controller.catalog.length,
                ),
              ),
            );
          }),

          const SliverToBoxAdapter(
            child: SizedBox(height: 80),
          ),
        ],
      ),
    );
  }
}
