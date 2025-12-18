import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/data_layer.dart';
// 👇 Pastikan import ini ada untuk akses Routes.HOME
import '../../app/routes/app_pages.dart';
import '../data/services/notification_service.dart';

class DepoController extends GetxController {
  final LocalStorageService _local = Get.find();
  final SupabaseService _cloud = Get.find();
  final GalonApiService _api = Get.find();

  // ===================== STATE =====================
  var stocks = <StockModel>[].obs;
  var cloudOrders = <Map<String, String>>[].obs;
  var catalog = <GalonModel>[].obs;

  var isLoading = false.obs;
  var currentUser = Rxn<User>();
  var isDarkMode = false.obs;
  var currentIndex = 0.obs;

  // ===================== INIT =====================
  @override
  void onInit() {
    super.onInit();

    // 1. Load Data Awal
    loadTheme();
    loadStocks();
    fetchCatalog();

    // 2. Cek User saat ini
    currentUser.value = _cloud.client.auth.currentUser;

    // 3. Listener Auth (Auto-logout / Auto-fetch data)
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
    Get.changeThemeMode(isDarkMode.value ? ThemeMode.dark : ThemeMode.light);
  }

  Future<void> toggleTheme() async {
    isDarkMode.toggle();
    Get.changeThemeMode(isDarkMode.value ? ThemeMode.dark : ThemeMode.light);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDark', isDarkMode.value);
  }

  // ===================== CATALOG API =====================
  Future<void> fetchCatalog() async {
    try {
      final data = await _api.fetchGalons();
      catalog.assignAll(data);
    } catch (e) {
      debugPrint("API Error: $e");
    }
  }

  // ===================== LOCAL HIVE (GUDANG LOKAL) =====================
  void loadStocks() {
    stocks.assignAll(_local.stockBox.values.toList());
  }

  void addStock(String item, int qty) {
    final newStock = StockModel(itemName: item, quantity: qty);
    _local.stockBox.add(newStock);
    loadStocks();

    Get.snackbar(
      "Stok Masuk",
      "$item (+$qty) tersimpan di gudang lokal",
      backgroundColor: Colors.orange.shade100,
      colorText: Colors.orange.shade900,
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void deleteStock(int index) {
    _local.stockBox.deleteAt(index);
    loadStocks();

    Get.snackbar(
      "Dihapus",
      "Stok lokal berhasil dihapus",
      backgroundColor: Colors.red.withOpacity(0.8),
      colorText: Colors.white,
      duration: const Duration(seconds: 1),
    );
  }

  // ===================== CLOUD ORDERS =====================
  Future<void> fetchCloudOrders() async {
    if (currentUser.value == null) {
      cloudOrders.clear();
      return;
    }

    try {
      isLoading.value = true;

      final response = await _cloud.client
          .from('orders')
          .select()
          .eq('user_id', currentUser.value!.id)
          .order('created_at', ascending: false);

      cloudOrders.assignAll(
        (response as List).map<Map<String, String>>((e) {
          return {
            'id': (e['id'] ?? '').toString(),
            'customer_name': (e['alamat'] ?? 'Tanpa Nama').toString(),
            'status': (e['status'] ?? 'Unknown').toString(),
            'total': (e['total'] ?? 0).toString(),
            'created_at': (e['created_at'] ?? '').toString(),
          };
        }).toList(),
      );
    } catch (e) {
      debugPrint("Cloud Fetch Error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addCloudOrder(
      String customerName, String orderDetail, int totalPrice) async {
    if (currentUser.value == null) {
      Get.snackbar("Akses Ditolak", "Login dulu",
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

      fetchCloudOrders();

      Get.snackbar("Order Sukses", "Total Rp $totalPrice berhasil disimpan",
          backgroundColor: Colors.green, colorText: Colors.white);
    } catch (e) {
      Get.snackbar("Gagal", e.toString(),
          backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  Future<void> deleteCloudOrder(String id) async {
    try {
      await _cloud.client.from('orders').delete().eq('id', id);
      cloudOrders.removeWhere((order) => order['id'] == id);

      Get.snackbar(
        "Terhapus",
        "Pesanan berhasil dihapus",
        backgroundColor: Colors.red.withOpacity(0.8),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 1),
      );
    } catch (e) {
      Get.snackbar("Gagal", "Error saat menghapus: $e",
          backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  // ===================== PROSES SEMUA PESANAN =====================
  Future<void> processAllOrders() async {
    if (cloudOrders.isEmpty) {
      Get.snackbar("Info", "Tidak ada pesanan untuk diproses",
          backgroundColor: Colors.grey, colorText: Colors.white);
      return;
    }

    try {
      isLoading.value = true;
      await Future.delayed(const Duration(seconds: 2));

      // Hapus data dari Cloud & Lokal
      for (var order in cloudOrders) {
        if (order['id'] != null) {
          await _cloud.client.from('orders').delete().eq('id', order['id']!);
        }
      }
      cloudOrders.clear();

      await NotificationService.showLocalNotification('Pesanan Diproses 🚚',
          'Semua pesanan cloud telah diserahkan ke kurir.');

      Get.snackbar(
        "Selesai",
        "Semua pesanan berhasil diproses & list dibersihkan",
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar("Gagal", "Error memproses: $e",
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  // ===================== NOTIFIKASI SIMULASI =====================
  Future<void> addOrderSimulation() async {
    try {
      isLoading.value = true;
      await Future.delayed(const Duration(seconds: 2));

      await NotificationService.showLocalNotification(
          'Pesanan Berhasil!', 'Galon sedang diproses untuk pengiriman.');

      Get.snackbar(
        'Sukses',
        'Pesanan simulasi berhasil dibuat & Notifikasi dikirim',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
    } catch (e) {
      Get.snackbar('Error', 'Gagal membuat pesanan');
    } finally {
      isLoading.value = false;
    }
  }

  // ===================== AUTH =====================
  Future<void> login(String email, String password) async {
    if (email.isEmpty || password.isEmpty) {
      Get.snackbar("Error", "Email & password wajib diisi");
      return;
    }

    try {
      isLoading.value = true;

      final res = await _cloud.client.auth
          .signInWithPassword(email: email.trim(), password: password);

      // Cek apakah login sukses (user tidak null)
      if (res.user != null) {
        // 🔥 FIX NAVIGASI: Gunakan Routes.HOME agar sesuai dengan AppPages
        Get.offAllNamed(Routes.HOME);

        Get.snackbar("Login Berhasil", "Selamat datang kembali",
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
      Get.snackbar("Error", "Data tidak boleh kosong");
      return;
    }

    try {
      isLoading.value = true;
      await _cloud.client.auth.signUp(
        email: email.trim(),
        password: password,
      );

      Get.snackbar("Registrasi Sukses", "Cek email untuk verifikasi",
          backgroundColor: Colors.blue, colorText: Colors.white);
    } catch (e) {
      Get.snackbar("Register Gagal", e.toString(),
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
