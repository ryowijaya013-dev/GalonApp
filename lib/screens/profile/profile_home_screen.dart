import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/profile_controller.dart';
import '../login/login_screen.dart';
import 'profile_screen.dart';

class ProfileHomeScreen extends StatelessWidget {
  const ProfileHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profileCtrl = Get.find<ProfileController>();

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 32),

          /// AVATAR & INFO
          Center(
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 50,
                  backgroundImage: AssetImage('assets/icon/app_icon.png'),
                ),
                const SizedBox(height: 12),

                /// NAMA
                Obx(() => Text(
                      profileCtrl.name.value.isEmpty
                          ? "Pengguna Baru"
                          : profileCtrl.name.value,
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    )),

                /// EMAIL
                Obx(() => Text(
                      profileCtrl.email.value.isEmpty
                          ? "belum login"
                          : profileCtrl.email.value,
                      style: const TextStyle(color: Colors.grey),
                    )),

                const SizedBox(height: 12),

                /// LEVEL
                Obx(() => Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.green.shade100,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        profileCtrl.level.value,
                        style: const TextStyle(color: Colors.green),
                      ),
                    )),
              ],
            ),
          ),

          const SizedBox(height: 24),

          /// INFO CARD
          Row(
            children: [
              _infoCard(
                title: "Saldo",
                value: "Rp ${profileCtrl.saldo.value}",
                icon: Icons.account_balance_wallet,
              ),
              const SizedBox(width: 12),
              _infoCard(
                title: "Total Order",
                value: "${profileCtrl.totalOrder.value}",
                icon: Icons.shopping_bag,
              ),
            ],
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

          /// 🔥 LOGOUT
          _menuItem(
            icon: Icons.logout,
            title: "Logout",
            color: Colors.red,
            onTap: () => _confirmLogout(profileCtrl),
          ),
        ],
      ),
    );
  }

  /// INFO CARD
  Widget _infoCard({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Expanded(
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(icon, color: Colors.green),
              const SizedBox(height: 8),
              Text(title, style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 4),
              Text(
                value,
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ],
          ),
        ),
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
        title: Text(title, style: TextStyle(color: color)),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  /// 🔥 LOGOUT CONFIRM + ANIMASI
  void _confirmLogout(ProfileController ctrl) {
    Get.defaultDialog(
      title: "Logout",
      middleText: "Yakin ingin keluar dari akun?",
      textCancel: "Batal",
      textConfirm: "Logout",
      confirmTextColor: Colors.white,
      buttonColor: Colors.red,
      onConfirm: () async {
        await ctrl.logout();

        /// 🔥 TRANSISI LOGOUT (SLIDE + FADE)
        Get.offAll(
          () => const LoginScreen(),
          transition: Transition.rightToLeftWithFade,
          duration: const Duration(milliseconds: 450),
        );

        Get.snackbar(
          "Logout",
          "Berhasil keluar",
          snackPosition: SnackPosition.BOTTOM,
        );
      },
    );
  }
}
