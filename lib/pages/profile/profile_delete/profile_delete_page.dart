import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'profile_delete_controller.dart';

class ProfileDeletePage extends StatelessWidget {
  const ProfileDeletePage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ProfileDeleteController());

    return Scaffold(
      appBar: AppBar(
        title: const Text("Profili Sil"),
        backgroundColor: Colors.redAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(
              Icons.warning_amber_rounded,
              size: 80,
              color: Colors.redAccent,
            ),
            const SizedBox(height: 20),

            Text(
              "Bu işlem GERİ ALINAMAZ!",
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(color: Colors.redAccent),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 12),

            const Text(
              "Profilinizi sildiğinizde:\n\n"
                  "• Hesabınız kalıcı olarak silinir\n"
                  "• Mesajlarınız kaybolur\n"
                  "• Tekrar geri getirilemez\n\n"
                  "Devam etmek istiyor musunuz?",
              textAlign: TextAlign.center,
            ),

            const Spacer(),

            /// ❌ VAZGEÇ
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Get.back(),
                child: const Text("Vazgeç"),
              ),
            ),

            const SizedBox(height: 12),

            /// 🔥 PROFİLİ SİL
            SizedBox(
              width: double.infinity,
              child: Obx(() {
                return controller.isLoading.value
                    ? const Center(child: CircularProgressIndicator())
                    : ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: controller.deleteProfile,
                  child: const Text(
                    "PROFİLİ KALICI OLARAK SİL",
                    style: TextStyle(color: Colors.white),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
