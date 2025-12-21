import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/data_layer.dart';
import '../../app/routes/app_pages.dart';
// 👇 Pastikan import ini ada
import '../data/services/notification_service.dart';

class DepoController extends GetxController {
  final SupabaseService _cloud = Get.find();
  final GalonApiService _api = Get.find();

  // ===================== STATE =====================
  var cloudOrders = <Map<String, dynamic>>[].obs;
  var catalog = <GalonModel>[].obs;

  var isLoading = false.obs;
  var currentUser = Rxn<User>();
  var isDarkMode = false.obs;
  var currentIndex = 0.obs;

  // ===================== INIT =====================
  @override
  void onInit() {
    super.onInit();

    loadTheme();
    fetchCatalog();

    currentUser.value = _cloud.client.auth.currentUser;

    _cloud.client.auth.onAuthStateChange.listen((data) {
      currentUser.value = data.session?.user;
      if (currentUser.value != null) {
        fetchCloudOrders();
      } else {
        cloudOrders.clear();
      }
    });
  }

  // ===================== THEME =====================
  Future<void> loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    isDarkMode.value = prefs.getBool('isDark') ?? false;
    Get.changeThemeMode(
      isDarkMode.value ? ThemeMode.dark : ThemeMode.light,
    );
  }

  Future<void> toggleTheme() async {
    isDarkMode.toggle();
    Get.changeThemeMode(
      isDarkMode.value ? ThemeMode.dark : ThemeMode.light,
    );
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDark', isDarkMode.value);
  }

  // ===================== CATALOG =====================
  Future<void> fetchCatalog() async {
    try {
      final data = await _api.fetchGalons();
      catalog.assignAll(data);
    } catch (e) {
      debugPrint("API Error: $e");
    }
  }

  // ===================== SUPABASE ORDERS =====================
  Future<void> fetchCloudOrders() async {
    if (currentUser.value == null) return;

    try {
      // isLoading.value = true; // Opsional: dimatikan agar tidak flicker saat auto-refresh

      final response = await _cloud.client
          .from('orders')
          .select()
          .eq('user_id', currentUser.value!.id)
          .order('created_at', ascending: false);

      cloudOrders.assignAll(
        (response as List).map<Map<String, dynamic>>((e) => {
              'id': e['id'], // Biarkan dynamic, nanti di-handle saat delete
              'customer_name': e['alamat'] ?? 'Tanpa Nama',
              'status': e['status'] ?? 'Baru',
              'total': e['total'],
              'created_at': e['created_at'],
            }),
      );
    } catch (e) {
      debugPrint("Fetch order error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addCloudOrder(
    String customerName,
    String orderDetail,
    int totalPrice,
  ) async {
    if (currentUser.value == null) {
      Get.snackbar("Akses Ditolak", "Silakan login terlebih dahulu",
          backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }

    try {
      await _cloud.client.from('orders').insert({
        'user_id': currentUser.value!.id,
        'alamat': '$customerName - $orderDetail',
        'total': totalPrice,
        'status': 'Baru',
      });

      // Refresh list
      await fetchCloudOrders();

      // 🔥 TAMPILKAN NOTIFIKASI
      await NotificationService.showLocalNotification(
        "Order Diterima!",
        "$orderDetail sedang diproses.",
      );

      Get.snackbar("Order Berhasil", "Total Rp $totalPrice",
          backgroundColor: Colors.green, colorText: Colors.white);
    } catch (e) {
      Get.snackbar("Order Gagal", e.toString(),
          backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  // 👇 PERBAIKAN LOGIKA DELETE SATUAN
  Future<void> deleteCloudOrder(dynamic id) async {
    try {
      // 1. Hapus dari Database Supabase
      await _cloud.client.from('orders').delete().eq('id', id);

      // 2. Hapus dari List Lokal (Update UI)
      // Gunakan toString() agar aman membandingkan int vs string
      cloudOrders.removeWhere((o) => o['id'].toString() == id.toString());

      Get.snackbar("Dihapus", "Pesanan dihapus",
          backgroundColor: Colors.red.withOpacity(0.8),
          colorText: Colors.white,
          duration: const Duration(seconds: 1));
    } catch (e) {
      Get.snackbar("Gagal", e.toString(),
          backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  // ===================== PROSES SEMUA PESANAN =====================
  // 👇 PERBAIKAN LOGIKA HAPUS SEMUA
  Future<void> processAllOrders() async {
    if (cloudOrders.isEmpty) {
      Get.snackbar("Info", "Tidak ada pesanan",
          backgroundColor: Colors.grey, colorText: Colors.white);
      return;
    }

    try {
      isLoading.value = true;

      // 1. Simulasi Loading
      await Future.delayed(const Duration(seconds: 2));

      // 2. Hapus SEMUA data order milik user ini di Supabase
      // Lebih efisien hapus by user_id daripada loop id satu-satu
      await _cloud.client
          .from('orders')
          .delete()
          .eq('user_id', currentUser.value!.id);

      // 3. Bersihkan List Lokal
      cloudOrders.clear();

      // 4. Notifikasi
      await NotificationService.showLocalNotification(
        'Pesanan Diproses 🚚',
        'Semua pesanan telah dikirim ke kurir',
      );

      Get.snackbar("Selesai", "Semua pesanan diproses & dihapus",
          backgroundColor: Colors.green, colorText: Colors.white);
    } catch (e) {
      Get.snackbar("Gagal", "Error: $e",
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  // ===================== AUTH =====================
  Future<void> login(String email, String password) async {
    try {
      isLoading.value = true;
      final res = await _cloud.client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );

      if (res.user != null) {
        Get.offAllNamed(Routes.HOME);
        Get.snackbar("Sukses", "Selamat datang kembali",
            backgroundColor: Colors.green, colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar("Login Gagal", e.toString(),
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> register(String email, String password) async {
    if (email.isEmpty || password.isEmpty) {
      Get.snackbar("Error", "Email dan password wajib diisi");
      return;
    }
    try {
      isLoading.value = true;
      final res = await _cloud.client.auth.signUp(
        email: email.trim(),
        password: password,
      );

      if (res.user != null) {
        Get.snackbar("Registrasi Berhasil", "Silakan login",
            backgroundColor: Colors.green, colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar("Registrasi Gagal", e.toString(),
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    await _cloud.client.auth.signOut();
    Get.offAllNamed('/login');
  }
}
