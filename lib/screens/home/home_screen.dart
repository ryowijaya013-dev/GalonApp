import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:galon/controllers/depo_controller.dart';
import 'package:galon/screens/orders/order_screen.dart';
import 'package:galon/screens/profile/profile_home_screen.dart';
import 'widgets/menu_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  PreferredSizeWidget _buildAppBar(
      int index, bool isDark, DepoController controller) {
    switch (index) {
      /// 🏠 HOME (BOLEH PUTIH)
      case 0:
        return AppBar(
          elevation: 0,
          backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
          foregroundColor: isDark ? Colors.white : Colors.black,
          titleSpacing: 12,
          title: _SearchBar(isDark: isDark),
          actions: [
            IconButton(
              icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
              onPressed: controller.toggleTheme,
            ),
            const _NotificationButton(),
          ],
        );

      /// 🧾 ORDERS (SOFT GREY / DARK)
      case 1:
        return AppBar(
          title: const Text("Pesanan Saya"),
          elevation: 0,
          backgroundColor:
              isDark ? const Color(0xFF121212) : const Color(0xFFF2F4F8),
          foregroundColor: isDark ? Colors.white : Colors.black,
        );

      /// 💬 CHAT (BIRU SOFT / DARK)
      case 2:
        return AppBar(
          title: const Text("Chat"),
          elevation: 0,
          backgroundColor: isDark
              ? const Color(0xFF121212)
              : const Color(0xFFE8EEFF), // biru lembut
          foregroundColor: isDark ? Colors.white : const Color(0xFF0F2DB3),
        );

      /// 👤 PROFILE (ABU CLEAN / DARK)
      case 3:
        return AppBar(
          title: const Text("Profil"),
          elevation: 0,
          backgroundColor:
              isDark ? const Color(0xFF121212) : const Color(0xFFF5F6FA),
          foregroundColor: isDark ? Colors.white : Colors.black,
        );

      default:
        return AppBar();
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<DepoController>();

    final pages = const [
      HomeContent(),
      OrderScreen(),
      ChatListScreen(),
      ProfileHomeScreen(),
    ];

    return Obx(() {
      final isDark = controller.isDarkMode.value;
      final index = controller.currentIndex.value;

      return Scaffold(
        backgroundColor:
            isDark ? const Color(0xFF121212) : const Color(0xFFF2F4F8),
        appBar: _buildAppBar(index, isDark, controller),
        body: IndexedStack(
          index: index,
          children: pages,
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: index,
          type: BottomNavigationBarType.fixed,
          backgroundColor: isDark ? const Color(0xFF1C1C1E) : Colors.white,
          selectedItemColor: isDark ? Colors.greenAccent : Colors.blue,
          unselectedItemColor:
              isDark ? Colors.grey.shade500 : Colors.grey.shade600,
          onTap: (i) => controller.currentIndex.value = i,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
            BottomNavigationBarItem(
                icon: Icon(Icons.shopping_cart), label: "Orders"),
            BottomNavigationBarItem(icon: Icon(Icons.chat), label: "Chat"),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
          ],
        ),
      );
    });
  }
}

////////////////////////////////////////////////////////////
/// 🔍 SEARCH BAR (KHUSUS HOME)
////////////////////////////////////////////////////////////
class _SearchBar extends StatelessWidget {
  final bool isDark;
  const _SearchBar({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.grey.shade200,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: const [
          Icon(Icons.search, size: 18, color: Colors.grey),
          SizedBox(width: 6),
          Text(
            "Search galon...",
            style: TextStyle(fontSize: 13, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

////////////////////////////////////////////////////////////
/// 🔔 NOTIFICATION
////////////////////////////////////////////////////////////
class _NotificationButton extends StatelessWidget {
  const _NotificationButton();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        IconButton(
          icon: const Icon(Icons.notifications_none),
          onPressed: () {},
        ),
        Positioned(
          right: 12,
          top: 12,
          child: Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: Colors.red,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    );
  }
}

/////////////////////////////////////////////////////////////
/// 🏠 HOME CONTENT (DARK MODE FIXED)
////////////////////////////////////////////////////////////
class HomeContent extends StatelessWidget {
  const HomeContent({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<DepoController>();

    return Obx(() {
      final isDark = controller.isDarkMode.value;

      return Container(
        color: isDark ? const Color(0xFF121212) : const Color(0xFFF2F4F8),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// 💳 HEADER SALDO
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: LinearGradient(
                    colors: isDark
                        ? const [
                            Color(0xFF1F1F1F),
                            Color(0xFF2A2A2A),
                          ]
                        : const [
                            Color(0xFF1A73E8),
                            Color(0xFF4285F4),
                          ],
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Saldo", style: TextStyle(color: Colors.white70)),
                        SizedBox(height: 4),
                        Text(
                          "Rp 120.000",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      "Promo 20%",
                      style: TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              Text(
                "Popular Menu",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black,
                ),
              ),

              const SizedBox(height: 12),

              Expanded(
                child: Obx(() {
                  if (controller.catalog.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  return GridView.builder(
                    itemCount: controller.catalog.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: 0.75,
                    ),
                    itemBuilder: (context, i) =>
                        MenuCard(item: controller.catalog[i]),
                  );
                }),
              ),
            ],
          ),
        ),
      );
    });
  }
}

////////////////////////////////////////////////////////////
/// 💬 CHAT LIST
////////////////////////////////////////////////////////////
class ChatListScreen extends StatelessWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        ListTile(
          leading: const CircleAvatar(child: Icon(Icons.store)),
          title: const Text("Admin Depo Bancar"),
          subtitle: const Text("Pesanan sedang dikirim 🚚"),
          trailing: const Text("09:30"),
          onTap: () => Get.to(() => const ChatDetailScreen()),
        ),
      ],
    );
  }
}

////////////////////////////////////////////////////////////
/// 💬 CHAT DETAIL (ADA INPUT)
////////////////////////////////////////////////////////////
class ChatDetailScreen extends StatelessWidget {
  const ChatDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Get.find<DepoController>().isDarkMode.value;
    final ctrl = TextEditingController();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Depo"),
        backgroundColor: isDark ? const Color(0xFF121212) : Colors.blue,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: const [
                _Bubble(text: "Halo, ada yang bisa dibantu?", isMe: false),
                _Bubble(text: "Pesanan saya gimana ya?", isMe: true),
                _Bubble(text: "Sedang dikirim 🚚", isMe: false),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(10),
            color: isDark ? const Color(0xFF1C1C1E) : Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: ctrl,
                    decoration: InputDecoration(
                      hintText: "Type message...",
                      filled: true,
                      fillColor: isDark
                          ? const Color(0xFF2A2A2A)
                          : Colors.grey.shade200,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: isDark ? Colors.greenAccent : Colors.blue,
                  child: const Icon(Icons.send, color: Colors.black),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  final String text;
  final bool isMe;
  const _Bubble({required this.text, required this.isMe});

  @override
  Widget build(BuildContext context) {
    final isDark = Get.find<DepoController>().isDarkMode.value;

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isMe
              ? (isDark ? Colors.greenAccent : Colors.blue)
              : (isDark ? const Color(0xFF1E1E1E) : Colors.grey.shade300),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isMe ? Colors.black : (isDark ? Colors.white : Colors.black),
          ),
        ),
      ),
    );
  }
}
