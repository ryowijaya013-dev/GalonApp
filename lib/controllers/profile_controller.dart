import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileController extends GetxController {
  /// =========================
  /// BASIC PROFILE
  /// =========================
  final name = ''.obs;
  final email = ''.obs;
  final phone = ''.obs;
  final address = ''.obs;

  /// =========================
  /// DUMMY / EXTRA (UI RAMAI)
  /// =========================
  final level = 'Member'.obs;
  final saldo = 50000.obs;
  final totalOrder = 3.obs;

  late SharedPreferences _prefs;

  /// =========================
  /// INIT
  /// =========================
  @override
  void onInit() {
    super.onInit();
    _initPrefs();
  }

  Future<void> _initPrefs() async {
    _prefs = await SharedPreferences.getInstance();
    _load();
  }

  /// =========================
  /// LOAD DATA
  /// =========================
  void _load() {
    name.value = _prefs.getString('profile_name') ?? '';
    email.value = _prefs.getString('profile_email') ?? '';
    phone.value = _prefs.getString('profile_phone') ?? '';
    address.value = _prefs.getString('profile_address') ?? '';

    /// dummy / extra
    level.value = _prefs.getString('profile_level') ?? 'Member';
    saldo.value = _prefs.getInt('profile_saldo') ?? 50000;
    totalOrder.value = _prefs.getInt('profile_total_order') ?? 3;
  }

  /// =========================
  /// SAVE PROFILE
  /// =========================
  Future<void> save() async {
    await _prefs.setString('profile_name', name.value);
    await _prefs.setString('profile_email', email.value);
    await _prefs.setString('profile_phone', phone.value);
    await _prefs.setString('profile_address', address.value);

    await _prefs.setString('profile_level', level.value);
    await _prefs.setInt('profile_saldo', saldo.value);
    await _prefs.setInt('profile_total_order', totalOrder.value);
  }

  /// =========================
  /// 🔥 LOGOUT REAL
  /// =========================
  Future<void> logout() async {
    await _prefs.clear();

    name.value = '';
    email.value = '';
    phone.value = '';
    address.value = '';

    level.value = 'Guest';
    saldo.value = 0;
    totalOrder.value = 0;
  }

  /// =========================
  /// HELPER
  /// =========================
  bool get isLoggedIn => name.value.isNotEmpty || email.value.isNotEmpty;
}
