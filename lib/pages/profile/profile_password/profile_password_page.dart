import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'profile_password_controller.dart';

class ProfilePasswordPage extends StatelessWidget {
  const ProfilePasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ProfilePasswordController());

    return Scaffold(
      appBar: AppBar(
        title: const Text("Şifre Değiştir"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            /// 🔒 Eski Şifre
            Obx(() => TextField(
              controller: controller.oldPasswordController,
              obscureText: !controller.oldPasswordVisible.value,
              decoration: InputDecoration(
                labelText: "Eski Şifre",
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: Icon(controller.oldPasswordVisible.value
                      ? Icons.visibility
                      : Icons.visibility_off),
                  onPressed: () {
                    controller.oldPasswordVisible.value =
                    !controller.oldPasswordVisible.value;
                  },
                ),
              ),
            )),
            const SizedBox(height: 20),

            /// 🔒 Yeni Şifre
            Obx(() => TextField(
              controller: controller.newPasswordController,
              obscureText: !controller.newPasswordVisible.value,
              decoration: InputDecoration(
                labelText: "Yeni Şifre",
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: Icon(controller.newPasswordVisible.value
                      ? Icons.visibility
                      : Icons.visibility_off),
                  onPressed: () {
                    controller.newPasswordVisible.value =
                    !controller.newPasswordVisible.value;
                  },
                ),
              ),
            )),
            const SizedBox(height: 20),

            /// 🔒 Yeni Şifre Tekrar
            Obx(() => TextField(
              controller: controller.confirmPasswordController,
              obscureText: !controller.confirmPasswordVisible.value,
              decoration: InputDecoration(
                labelText: "Yeni Şifre (Tekrar)",
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: Icon(controller.confirmPasswordVisible.value
                      ? Icons.visibility
                      : Icons.visibility_off),
                  onPressed: () {
                    controller.confirmPasswordVisible.value =
                    !controller.confirmPasswordVisible.value;
                  },
                ),
              ),
            )),
            const SizedBox(height: 30),

            /// 💾 Değiştir Butonu
            SizedBox(
              width: double.infinity,
              child: Obx(() => ElevatedButton.icon(
                icon: controller.isLoading.value
                    ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
                    : const Icon(Icons.lock_open),
                label: Text(controller.isLoading.value
                    ? "Bekleyin..."
                    : "Şifreyi Değiştir"),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: controller.changePassword,
              )),
            ),
          ],
        ),
      ),
    );
  }
}
