import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../widgets/txt_form_field.dart';
import 'user_password_controller.dart';

class UserPasswordPage extends StatelessWidget {
  const UserPasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(UserPasswordController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Şifremi Unuttum'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 20),

            Icon(
              Icons.lock_reset,
              size: 80,
              color: Get.theme.colorScheme.primary,
            ),

            const SizedBox(height: 20),

            Text(
              'Email adresini gir\nşifre sıfırlama bağlantısı gönderelim',
              textAlign: TextAlign.center,
              style: Get.textTheme.bodyMedium,
            ),

            const SizedBox(height: 30),

            MyTextFormfield(
              controller: controller.emailController,
              labelText: 'Email',
              keyboardType: TextInputType.emailAddress,
              prefixIcon: const Icon(Icons.email_outlined),
            ),

            const SizedBox(height: 30),

            Obx(() {
              return SizedBox(
                height: 48,
                child: controller.isLoading.value
                    ? const Center(child: CircularProgressIndicator())
                    : ElevatedButton(
                  onPressed: controller.resetPassword,
                  child: const Text('Şifre Sıfırla'),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
