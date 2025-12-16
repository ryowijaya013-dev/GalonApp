import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/depo_controller.dart';

class LoginScreen extends GetView<DepoController> {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final emailC = TextEditingController();
    final passC = TextEditingController();

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.water_drop, size: 80, color: Colors.blue),
                const SizedBox(height: 16),
                const Text("Depo Bancar Login",
                    textAlign: TextAlign.center,
                    style:
                        TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 32),
                TextField(
                    controller: emailC,
                    decoration: const InputDecoration(
                        labelText: "Email",
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.email))),
                const SizedBox(height: 16),
                TextField(
                    controller: passC,
                    obscureText: true,
                    decoration: const InputDecoration(
                        labelText: "Password",
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.lock))),
                const SizedBox(height: 24),
                Obx(() => controller.isLoading.value
                    ? const Center(child: CircularProgressIndicator())
                    : ElevatedButton(
                        onPressed: () =>
                            controller.login(emailC.text, passC.text),
                        style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            backgroundColor: Colors.blue.shade700),
                        child: const Text("MASUK"),
                      )),
                const SizedBox(height: 12),
                TextButton(
                    onPressed: () =>
                        controller.register(emailC.text, passC.text),
                    child: const Text("Belum punya akun? Daftar di sini")),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
