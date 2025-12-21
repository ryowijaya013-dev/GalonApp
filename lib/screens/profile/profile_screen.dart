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

    ever(profileCtrl.name, (_) => _nameCtrl.text = profileCtrl.name.value);
    ever(profileCtrl.email, (_) => _emailCtrl.text = profileCtrl.email.value);
    ever(profileCtrl.phone, (_) => _phoneCtrl.text = profileCtrl.phone.value);
    ever(profileCtrl.address, (_) => _addressCtrl.text = profileCtrl.address.value);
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
    Get.snackbar(
      'Berhasil',
      'Data profil berhasil diperbarui!',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
    );
  }

  Future<void> _fillWithLocation(bool useGPS) async {
    await locCtrl.getLocation(useGPS: useGPS);
    final lat = locCtrl.latitude.value;
    final lng = locCtrl.longitude.value;
    final accMeters = locCtrl.accuracyMeters.value;
    final addressString =
        'Lat: ${lat.toStringAsFixed(6)}, Lng: ${lng.toStringAsFixed(6)}\n(Akurasi: ±$accMeters m)';

    _addressCtrl.text = addressString;
    Get.to(() => const MapScreen());
  }

  @override
  Widget build(BuildContext context) {
    // 1. Deteksi apakah sedang Dark Mode
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // 2. Tentukan warna dinamis berdasarkan mode
    final backgroundColor = isDark ? Colors.black : Colors.grey[100];
    final cardColor = isDark ? Colors.grey[900] : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;
    final labelColor = isDark ? Colors.grey[400] : Colors.grey[600];

    return Scaffold(
      backgroundColor: backgroundColor, // Background scaffold dinamis
      appBar: AppBar(
        title: const Text('Edit Profil', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // --- HEADER SECTION (Avatar) ---
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(bottom: 24),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const CircleAvatar(
                          radius: 50,
                          backgroundColor: Colors.grey,
                          backgroundImage: AssetImage('assets/icon/app_icon.png'),
                          child: Icon(Icons.person, size: 50, color: Colors.white),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.camera_alt,
                            color: Theme.of(context).primaryColor, size: 20),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Obx(() => Text(
                        profileCtrl.name.value.isEmpty
                            ? "Pengguna Baru"
                            : profileCtrl.name.value,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      )),
                  Obx(() => Text(
                        profileCtrl.email.value.isEmpty
                            ? "belum.ada@email.com"
                            : profileCtrl.email.value,
                        style: const TextStyle(color: Colors.white70),
                      )),
                ],
              ),
            ),

            // --- FORM SECTION ---
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    _buildTextField(
                      controller: _nameCtrl,
                      label: 'Nama Lengkap',
                      icon: Icons.person_outline,
                      cardColor: cardColor!,
                      textColor: textColor,
                      labelColor: labelColor!,
                      validator: (v) =>
                          (v ?? '').trim().isEmpty ? 'Nama wajib diisi' : null,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _emailCtrl,
                      label: 'Alamat Email',
                      icon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      cardColor: cardColor,
                      textColor: textColor,
                      labelColor: labelColor,
                      validator: (v) {
                        final s = (v ?? '').trim();
                        if (s.isEmpty) return 'Email wajib diisi';
                        if (!GetUtils.isEmail(s)) return 'Format email salah';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _phoneCtrl,
                      label: 'Nomor Telepon',
                      icon: Icons.phone_android_outlined,
                      keyboardType: TextInputType.phone,
                      cardColor: cardColor,
                      textColor: textColor,
                      labelColor: labelColor,
                    ),
                    const SizedBox(height: 16),

                    // Alamat Special Case
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _buildTextField(
                            controller: _addressCtrl,
                            label: 'Alamat / Koordinat',
                            icon: Icons.map_outlined,
                            maxLines: 2,
                            cardColor: cardColor,
                            textColor: textColor,
                            labelColor: labelColor,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          children: [
                            IconButton.filledTonal(
                              onPressed: () => _fillWithLocation(true),
                              tooltip: "Ambil GPS",
                              icon: const Icon(Icons.my_location),
                            ),
                            const SizedBox(height: 4),
                            IconButton.outlined(
                              onPressed: () => Get.to(() => const MapScreen()),
                              tooltip: "Lihat Peta",
                              icon: const Icon(Icons.map),
                            ),
                          ],
                        )
                      ],
                    ),

                    const SizedBox(height: 32),

                    // --- SAVE BUTTON ---
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _saveProfile,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).primaryColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 2,
                        ),
                        child: const Text(
                          'SIMPAN PERUBAHAN',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper widget yang sudah di-upgrade support Dark Mode
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required Color cardColor,
    required Color textColor,
    required Color labelColor,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: cardColor, // Menggunakan warna dinamis (Putih/Abu Gelap)
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        validator: validator,
        maxLines: maxLines,
        style: TextStyle(color: textColor), // Pastikan warna teks kontras
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: labelColor), // Label biar gak samar
          prefixIcon: Icon(icon, color: labelColor),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: cardColor, // Fill color ngikutin card
          contentPadding:
              const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        ),
      ),
    );
  }
}