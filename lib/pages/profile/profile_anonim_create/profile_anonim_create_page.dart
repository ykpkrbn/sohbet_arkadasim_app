import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'profile_anonim_creat_controller.dart';

class ProfileAnonimCreatePage extends StatelessWidget {
  ProfileAnonimCreatePage({super.key});

  final controller = Get.put(ProfileAnonimCreateController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Hesap Oluştur"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              "Hesabını Email ile Kalıcı Hale Getir",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 30),

            TextField(
              controller: controller.emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email),
              ),
            ),

            const SizedBox(height: 16),

            Obx(() => TextField(
              controller: controller.passwordController,
              obscureText: controller.obscure.value,
              decoration: InputDecoration(
                labelText: 'Şifre',
                prefixIcon: const Icon(Icons.lock),
                suffixIcon: IconButton(
                  icon: Icon(
                    controller.obscure.value
                        ? Icons.visibility_off
                        : Icons.visibility,
                  ),
                  onPressed: () {
                    controller.obscure.toggle();
                  },
                ),
              ),
            )),

            const SizedBox(height: 16),

            Obx(() => TextField(
              controller: controller.passwordAgainController,
              obscureText: controller.obscure.value,
              decoration: const InputDecoration(
                labelText: 'Şifre Tekrar',
                prefixIcon: Icon(Icons.lock_outline),
              ),
            )),

            const SizedBox(height: 30),

            Obx(() {
              return controller.isLoading.value
                  ? const CircularProgressIndicator()
                  : SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: controller.linkAnonymousWithEmail,
                  child: const Text("Hesabı Bağla"),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
