import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/location_controller.dart';
import '../../controllers/profile_controller.dart';
import '../location/map_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ProfileController profileCtrl = Get.find<ProfileController>();
  final LocationController locCtrl = Get.find<LocationController>();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _addressCtrl;

  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: profileCtrl.name.value);
    _emailCtrl = TextEditingController(text: profileCtrl.email.value);
    _phoneCtrl = TextEditingController(text: profileCtrl.phone.value);
    _addressCtrl = TextEditingController(text: profileCtrl.address.value);

    // Keep controllers in sync when prefs finish loading
    ever(profileCtrl.name, (_) => _nameCtrl.text = profileCtrl.name.value);
    ever(profileCtrl.email, (_) => _emailCtrl.text = profileCtrl.email.value);
    ever(profileCtrl.phone, (_) => _phoneCtrl.text = profileCtrl.phone.value);
    ever(profileCtrl.address,
        (_) => _addressCtrl.text = profileCtrl.address.value);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    profileCtrl.name.value = _nameCtrl.text.trim();
    profileCtrl.email.value = _emailCtrl.text.trim();
    profileCtrl.phone.value = _phoneCtrl.text.trim();
    profileCtrl.address.value = _addressCtrl.text.trim();
    await profileCtrl.save();
    Get.snackbar('Sukses', 'Data profil tersimpan',
        snackPosition: SnackPosition.BOTTOM);
  }

  Future<void> _fillWithLocation(bool useGPS) async {
    await locCtrl.getLocation(useGPS: useGPS);
    final lat = locCtrl.latitude.value;
    final lng = locCtrl.longitude.value;
    final accMeters = locCtrl.accuracyMeters.value;
    final label = locCtrl.accuracyLabel.value.toUpperCase();
    final took = locCtrl.fetchDurationSeconds.value;
    final prov = locCtrl.provider.value;
    _addressCtrl.text =
        'Lat: ${lat.toStringAsFixed(6)}, Lng: ${lng.toStringAsFixed(6)} (±$accMeters m, $label, ${took}s, $prov)';
    // Open the map so the user can see the location on the map immediately
    // and the MapScreen will automatically center on the updated coordinates.
    Get.to(() => const MapScreen());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(labelText: 'Nama'),
                    validator: (v) =>
                        (v ?? '').trim().isEmpty ? 'Nama wajib diisi' : null,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _emailCtrl,
                    decoration: const InputDecoration(labelText: 'Email'),
                    keyboardType: TextInputType.emailAddress,
                    validator: (v) {
                      final s = (v ?? '').trim();
                      if (s.isEmpty) return 'Email wajib diisi';
                      if (!GetUtils.isEmail(s)) {
                        return 'Format email tidak valid';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _phoneCtrl,
                    decoration: const InputDecoration(labelText: 'No. Telepon'),
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _addressCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Alamat / Lokasi'),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.gps_fixed),
                          label: const Text('Isi dari GPS'),
                          onPressed: () => _fillWithLocation(true),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.network_wifi),
                          label: const Text('Isi dari Network'),
                          onPressed: () => _fillWithLocation(false),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _saveProfile,
                          child: const Text('Simpan'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Get.to(() => MapScreen()),
                          child: const Text('Buka Peta'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text('Pratinjau Data:',
                style: TextStyle(fontWeight: FontWeight.bold)),
            Obx(() => Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Nama: ${profileCtrl.name.value}\nEmail: ${profileCtrl.email.value}\nNo: ${profileCtrl.phone.value}\nAlamat: ${profileCtrl.address.value}',
                        style: const TextStyle(fontSize: 14),
                      ),
                      const SizedBox(height: 8),
                      const Text('Lokasi Terakhir:',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(
                        'Lat: ${locCtrl.latitude.value.toStringAsFixed(6)}, Lng: ${locCtrl.longitude.value.toStringAsFixed(6)}',
                        style: const TextStyle(fontSize: 13),
                      ),
                      Text(
                        'Accuracy: ${locCtrl.accuracyMeters.value} m (${locCtrl.accuracyLabel.value.toUpperCase()})',
                        style: const TextStyle(fontSize: 13),
                      ),
                      Text(
                        'Provider: ${locCtrl.provider.value} — Took: ${locCtrl.fetchDurationSeconds.value}s — Time: ${locCtrl.timestamp.value}',
                        style:
                            const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }
}
