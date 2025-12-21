import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'profile_screen.dart';
import '../../controllers/profile_controller.dart';

class ProfileHomeScreen extends StatelessWidget {
  const ProfileHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profileCtrl = Get.find<ProfileController>();

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 32),

          // Avatar & Info (REACTIVE)
          Center(
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 50,
                  backgroundImage: AssetImage('assets/icon/app_icon.png'),
                ),
                const SizedBox(height: 12),

                /// 🔥 NAMA (AUTO UPDATE)
                Obx(() => Text(
                      profileCtrl.name.value.isEmpty
                          ? "Pengguna Baru"
                          : profileCtrl.name.value,
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    )),

                /// 🔥 EMAIL (AUTO UPDATE)
                Obx(() => Text(
                      profileCtrl.email.value.isEmpty
                          ? "belum.ada@email.com"
                          : profileCtrl.email.value,
                      style: const TextStyle(color: Colors.grey),
                    )),
              ],
            ),
          ),

          const SizedBox(height: 32),

          _menuItem(
            icon: Icons.person,
            title: "My Account",
            onTap: () => Get.to(() => const ProfileScreen()),
          ),
          _menuItem(
            icon: Icons.settings,
            title: "Settings",
            onTap: () {},
          ),
          _menuItem(
            icon: Icons.help_outline,
            title: "Help Center",
            onTap: () {},
          ),
          _menuItem(
            icon: Icons.logout,
            title: "Logout",
            color: Colors.red,
            onTap: () {},
          ),
        ],
      ),
    );
  }

  Widget _menuItem({
    required IconData icon,
    required String title,
    Color? color,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(
          title,
          style: TextStyle(color: color),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
