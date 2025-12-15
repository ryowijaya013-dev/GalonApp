import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileController extends GetxController {
  final name = ''.obs;
  final email = ''.obs;
  final phone = ''.obs;
  final address = ''.obs;

  late SharedPreferences _prefs;

  @override
  void onInit() {
    super.onInit();
    _initPrefs();
  }

  Future<void> _initPrefs() async {
    _prefs = await SharedPreferences.getInstance();
    _load();
  }

  void _load() {
    name.value = _prefs.getString('profile_name') ?? '';
    email.value = _prefs.getString('profile_email') ?? '';
    phone.value = _prefs.getString('profile_phone') ?? '';
    address.value = _prefs.getString('profile_address') ?? '';
  }

  Future<void> save() async {
    await _prefs.setString('profile_name', name.value);
    await _prefs.setString('profile_email', email.value);
    await _prefs.setString('profile_phone', phone.value);
    await _prefs.setString('profile_address', address.value);
  }

  Future<void> clear() async {
    await _prefs.remove('profile_name');
    await _prefs.remove('profile_email');
    await _prefs.remove('profile_phone');
    await _prefs.remove('profile_address');
    _load();
  }
}
