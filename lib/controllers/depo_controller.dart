import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/data_layer.dart';
import '../../app/routes/app_pages.dart';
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

  // ===================== ORDER SELECTION =====================
  var selectedOrders = <Map<String, dynamic>>[].obs;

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
        selectedOrders.clear();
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

  // ===================== FETCH ORDERS =====================
  Future<void> fetchCloudOrders() async {
    if (currentUser.value == null) return;

    try {
      final response = await _cloud.client
          .from('orders')
          .select()
          .eq('user_id', currentUser.value!.id)
          .order('created_at', ascending: false);

      cloudOrders.assignAll(
        (response as List).map<Map<String, dynamic>>((e) => {
              'id': e['id'],
              'customer_name': e['alamat'] ?? 'Tanpa Nama',
              'status': e['status'] ?? 'Baru',
              'total': e['total'],
              'created_at': e['created_at'],
            }),
      );
    } catch (e) {
      debugPrint("Fetch order error: $e");
    }
  }

  // ===================== ADD ORDER =====================
  Future<void> addCloudOrder(
    String customerName,
    String orderDetail,
    int totalPrice,
  ) async {
    if (currentUser.value == null) {
      Get.snackbar(
        "Akses Ditolak",
        "Silakan login terlebih dahulu",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    try {
      await _cloud.client.from('orders').insert({
        'user_id': currentUser.value!.id,
        'alamat': '$customerName - $orderDetail',
        'total': totalPrice,
        'status': 'Baru',
      });

      await fetchCloudOrders();

      await NotificationService.showLocalNotification(
        "Order Diterima!",
        "$orderDetail sedang diproses.",
      );

      Get.snackbar(
        "Order Berhasil",
        "Total Rp $totalPrice",
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        "Order Gagal",
        e.toString(),
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // ===================== DELETE SINGLE =====================
  Future<void> deleteCloudOrder(dynamic id) async {
    try {
      await _cloud.client
          .from('orders')
          .delete()
          .eq('user_id', currentUser.value!.id)
          .eq('id', id);

      cloudOrders.removeWhere((o) => o['id'] == id);
      selectedOrders.removeWhere((o) => o['id'] == id);

      Get.snackbar(
        "Dihapus",
        "Pesanan berhasil dihapus",
        backgroundColor: Colors.red.withOpacity(0.85),
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        "Gagal",
        e.toString(),
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // ===================== SELECT ORDER (FIXED) =====================
  void toggleOrderSelection(Map<String, dynamic> order) {
    final id = order['id'];
    final exist = selectedOrders.any((o) => o['id'] == id);

    if (exist) {
      selectedOrders.removeWhere((o) => o['id'] == id);
    } else {
      selectedOrders.add(order);
    }
  }

  bool isSelected(dynamic id) {
    return selectedOrders.any((o) => o['id'] == id);
  }

  int get selectedTotal {
    return selectedOrders.fold<int>(
      0,
      (sum, o) => sum + (o['total'] as int),
    );
  }

  // ===================== PROCESS SELECTED (STABLE) =====================
  Future<void> processSelectedOrders() async {
    if (selectedOrders.isEmpty) return;

    try {
      isLoading.value = true;

      await Future.delayed(const Duration(milliseconds: 600));

      final ids = selectedOrders.map((o) => o['id']).toList();

      await _cloud.client
          .from('orders')
          .delete()
          .eq('user_id', currentUser.value!.id)
          .inFilter('id', ids);

      cloudOrders.removeWhere((o) => ids.contains(o['id']));
      selectedOrders.clear();

      await NotificationService.showLocalNotification(
        "Pesanan Diproses 🚚",
        "Pesanan berhasil dikirim",
      );

      Get.snackbar(
        "Sukses",
        "Pesanan berhasil diproses",
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        "Gagal",
        e.toString(),
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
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
        Get.snackbar(
          "Sukses",
          "Selamat datang kembali",
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        "Login Gagal",
        e.toString(),
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> register(String email, String password) async {
    try {
      isLoading.value = true;
      final res = await _cloud.client.auth.signUp(
        email: email.trim(),
        password: password,
      );

      if (res.user != null) {
        Get.snackbar(
          "Registrasi Berhasil",
          "Silakan login",
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        "Registrasi Gagal",
        e.toString(),
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    await _cloud.client.auth.signOut();
    Get.offAllNamed('/login');
  }
}
