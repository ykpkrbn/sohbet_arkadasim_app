import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sohbet_arkadasim_app/pages/user/user_register/user_register_controller.dart';
import '../../../widgets/txt_form_field.dart';

class UserRegisterPage extends StatelessWidget {
  const UserRegisterPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(UserRegisterController());
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      appBar: AppBar(
        title: const Text('Kayıt Ol'),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 🔹 Başlık
            Text(
              "Hadi Başlayalım!",
              style: theme.textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              "Hesabını oluşturmak için bilgilerini doldur.",
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),

            // 🔹 Form Alanları
            MyTextFormfield(
              controller: controller.nameController,
              keyboardType: TextInputType.name,
              labelText: 'Adınızı Giriniz',
              prefixIcon: const Icon(Icons.person),
            ),
            const SizedBox(height: 15),
            MyTextFormfield(
              controller: controller.nicknameController,
              keyboardType: TextInputType.name,
              labelText: 'Kullanıcı Adı Giriniz',
              prefixIcon: const Icon(Icons.alternate_email),
            ),
            const SizedBox(height: 15),
            MyTextFormfield(
              controller: controller.emailController,
              keyboardType: TextInputType.emailAddress,
              labelText: 'Email Giriniz',
              prefixIcon: const Icon(Icons.email),
            ),
            const SizedBox(height: 15),
            Obx(() => MyTextFormfield(
              controller: controller.passwordController,
              keyboardType: TextInputType.visiblePassword,
              labelText: 'Şifrenizi Giriniz',
              prefixIcon: const Icon(Icons.lock),
              obscureText: controller.isPasswordHidden.value,
              suffixIcon: IconButton(
                icon: Icon(
                  controller.isPasswordHidden.value
                      ? Icons.visibility_off
                      : Icons.visibility,
                ),
                onPressed: controller.togglePasswordVisibility,
              ),
            )),
            const SizedBox(height: 15),
            Obx(() => MyTextFormfield(
              controller: controller.password2Controller,
              keyboardType: TextInputType.visiblePassword,
              labelText: 'Şifrenizi Tekrar Giriniz',
              prefixIcon: const Icon(Icons.lock),
              obscureText: controller.isPassword2Hidden.value,
              suffixIcon: IconButton(
                icon: Icon(
                  controller.isPassword2Hidden.value
                      ? Icons.visibility_off
                      : Icons.visibility,
                ),
                onPressed: controller.togglePassword2Visibility,
              ),
            )),

            const SizedBox(height: 25),
            // 🔹 Kayıt Ol Butonu
            Obx(() => ElevatedButton(
              onPressed: controller.isLoading.value
                  ? null
                  : () async {
                Get.focusScope?.unfocus();
                await controller.userRegister();
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                backgroundColor: theme.colorScheme.primary,
              ),
              child: controller.isLoading.value
                  ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                ),
              )
                  : const Text(
                "Kayıt Ol",
                style: TextStyle(fontSize: 16),
              ),
            )),
            const SizedBox(height: 20),

            // 🔹 Zaten Hesabım Var
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("Zaten Hesabın Var? "),
                TextButton(
                  onPressed: () => Get.back(),
                  child: const Text(
                    "Giriş Yap",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
