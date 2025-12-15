import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/data_layer.dart';

class DepoController extends GetxController {
  final LocalStorageService _local = Get.find();
  final SupabaseService _cloud = Get.find();
  final GalonApiService _api = Get.find();

  // State
  var stocks = <StockModel>[].obs;
  var cloudOrders = <Map<String, dynamic>>[].obs;
  var catalog = <GalonModel>[].obs;
  var isLoading = false.obs;
  var currentUser = Rxn<User>();
  var isDarkMode = false.obs;
  var currentIndex = 0.obs; // BottomNavigation

  @override
  void onInit() {
    super.onInit();
    loadTheme();
    loadStocks();
    fetchCatalog();
    currentUser.value = _cloud.client.auth.currentUser;

    _cloud.client.auth.onAuthStateChange.listen((data) {
      currentUser.value = data.session?.user;
      if (currentUser.value != null)
        fetchCloudOrders();
      else
        cloudOrders.clear();
    });
  }

  // ===================== Theme =====================
  Future<void> loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    isDarkMode.value = prefs.getBool('isDark') ?? false;
    Get.changeThemeMode(isDarkMode.value ? ThemeMode.dark : ThemeMode.light);
  }

  Future<void> toggleTheme() async {
    isDarkMode.value = !isDarkMode.value;
    Get.changeThemeMode(isDarkMode.value ? ThemeMode.dark : ThemeMode.light);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDark', isDarkMode.value);
  }

  // ===================== Catalog API =====================
  Future<void> fetchCatalog() async {
    try {
      final data = await _api.fetchGalons();
      catalog.assignAll(data);
    } catch (e) {
      debugPrint("API Error: $e");
    }
  }

  // ===================== Local Hive =====================
  void loadStocks() => stocks.assignAll(_local.stockBox.values.toList());

  void addStock(String item, int qty) {
    final newStock = StockModel(itemName: item, quantity: qty);
    _local.stockBox.add(newStock);
    loadStocks();
    Get.snackbar("Stok Masuk", "$item (+ $qty) tersimpan di Local",
        backgroundColor: Colors.orange.shade100,
        colorText: Colors.orange.shade900,
        snackPosition: SnackPosition.BOTTOM);
  }

  void deleteStock(int index) {
    _local.stockBox.deleteAt(index);
    loadStocks();
  }

  // ===================== Cloud Orders =====================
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

      cloudOrders.assignAll((response as List).map((e) {
        return {
          'id': e['id'],
          'title': 'Status: ${e['status'] ?? "Unknown"}',
          'content': '${e['alamat']}\nTotal: Rp ${e['total'] ?? 0}',
          'created_at': e['created_at'],
        };
      }).toList());
    } catch (e) {
      debugPrint("Error Fetch: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addCloudOrder(
      String customerName, String orderDetail, int totalPrice) async {
    if (currentUser.value == null) {
      Get.snackbar("Akses Ditolak", "Login dulu Dawg!",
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
      Get.snackbar("Order Sukses", "Total: Rp $totalPrice berhasil disimpan!",
          backgroundColor: Colors.green, colorText: Colors.white);
    } catch (e) {
      Get.snackbar("Gagal", "Error: $e",
          backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  // ===================== Authentication =====================
  Future<void> login(String email, String password) async {
    if (email.isEmpty || password.isEmpty) {
      Get.snackbar("Eits", "Isi email password dulu.");
      return;
    }
    try {
      isLoading.value = true;
      await _cloud.client.auth
          .signInWithPassword(email: email.trim(), password: password);
      Get.offAllNamed('/home');
      Get.snackbar("Welcome", "Selamat datang kembali!",
          backgroundColor: Colors.green, colorText: Colors.white);
    } catch (e) {
      Get.snackbar("Login Gagal", e.toString(),
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> register(String email, String password) async {
    if (email.isEmpty || password.isEmpty) {
      Get.snackbar("Waduh", "Data gak boleh kosong.");
      return;
    }
    try {
      isLoading.value = true;
      await _cloud.client.auth.signUp(email: email.trim(), password: password);
      Get.snackbar("Sukses", "Cek email lo buat verifikasi!",
          backgroundColor: Colors.blue, colorText: Colors.white);
    } catch (e) {
      Get.snackbar("Register Error", e.toString(),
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
