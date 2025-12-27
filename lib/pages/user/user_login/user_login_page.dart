import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../widgets/txt_form_field.dart';
import '../../settings/settings_page.dart';
import 'user_login_controller.dart';
import '../user_password/user_password_page.dart';
import '../user_register/user_register_page.dart';

class UserLoginPage extends StatelessWidget {
  const UserLoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(UserLoginController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Giriş Yap'),
        actions: [
          IconButton(
            onPressed: () => Get.to(() => const SettingsPage()),
            icon: const Icon(Icons.settings),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 36),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 40),

            /// LOGO / TITLE
            Icon(
              Icons.chat_bubble_outline,
              size: 90,
              color: Get.theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              "Tekrar Hoş Geldin 👋",
              textAlign: TextAlign.center,
              style: Get.textTheme.headlineSmall,
            ),
            const SizedBox(height: 40),

            /// EMAIL
            MyTextFormfield(
              controller: controller.emailController,
              keyboardType: TextInputType.emailAddress,
              labelText: 'Email',
              prefixIcon: const Icon(Icons.email_outlined),
            ),
            const SizedBox(height: 16),

            /// PASSWORD
            Obx(() {
              return MyTextFormfield(
                controller: controller.passwordController,
                labelText: 'Şifre',
                keyboardType: TextInputType.visiblePassword,
                prefixIcon: const Icon(Icons.lock_outline),
                obscureText: controller.isPasswordVisible.value,
                suffixIcon: IconButton(
                  icon: Icon(
                    controller.isPasswordVisible.value
                        ? Icons.visibility_off
                        : Icons.visibility,
                  ),
                  onPressed: controller.togglePasswordVisibility,
                ),
              );
            }),

            const SizedBox(height: 10),

            /// FORGOT + REGISTER
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: () => Get.to(() => const UserPasswordPage()),
                  child: const Text('Şifremi Unuttum'),
                ),
                Row(
                  children: [
                    const Text("Hesabın yok mu?"),
                    TextButton(
                      onPressed: () =>
                          Get.to(() => const UserRegisterPage()),
                      child: const Text('Kayıt Ol'),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 20),

            /// LOGIN BUTTON
            Obx(() {
              return controller.isLoading.value
                  ? const Center(child: CircularProgressIndicator())
                  : SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: controller.userLogin,
                  child: const Text("Giriş Yap"),
                ),
              );
            }),

            const SizedBox(height: 20),



            /// DIVIDER
            Row(
              children: const [
                Expanded(child: Divider()),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text("veya"),
                ),
                Expanded(child: Divider()),
              ],
            ),

            const SizedBox(height: 30),

            /// ANONIM LOGIN
            Obx(() {
              return controller.isLoading.value
                  ? const SizedBox()
                  : SizedBox(
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[700]),
                  onPressed: () {
                    _showAnonymousDialog(context, controller);
                  },
                  child: const Text("Anonim Giriş"),
                ),
              );
            }),

            const SizedBox(height: 30),

            /// DIVIDER
            Row(
              children: const [
                Expanded(child: Divider()),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text("veya"),
                ),
                Expanded(child: Divider()),
              ],
            ),

            const SizedBox(height: 24),

            /// GOOGLE BUTTON
            _SocialLoginButton(
              text: "Google ile Giriş Yap",
              icon: FontAwesomeIcons.google,
              color: Colors.redAccent,
              onPressed: controller.signInWithGoogle,
            ),

            const SizedBox(height: 12),

            /// FACEBOOK BUTTON
            _SocialLoginButton(
              text: "Facebook ile Giriş Yap",
              icon: FontAwesomeIcons.facebook,
              color: Colors.blueAccent,
              onPressed: controller.signInWithFacebook,
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  void _showAnonymousDialog(
      BuildContext context, UserLoginController controller) {
    final TextEditingController nicknameController = TextEditingController();

    Get.defaultDialog(
      title: "Anonim Giriş",
      content: Column(
        children: [
          MyTextFormfield(
            controller: nicknameController,
            labelText: "Kullanıcı Adı",
            prefixIcon: const Icon(Icons.person_outline),
          ),
          const SizedBox(height: 20),
          Obx(() {
            return controller.isLoading.value
                ? const CircularProgressIndicator()
                : SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  final nickname = nicknameController.text.trim();

                  if (nickname.isEmpty) {
                    Get.snackbar("Hata", "Lütfen kullanıcı adı girin");
                    return;
                  }

                  final success =
                  await controller.signInAnonymouslyWithNickname(nickname);

                  if (success) {
                    nicknameController.clear();
                  }
                },

                child: controller.isLoading.value ? const CircularProgressIndicator() :  Text("Giriş Yap"),
              ),
            );
          }),
        ],
      ),
    );
  }

}


class _SocialLoginButton extends StatelessWidget {
  final String text;
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  const _SocialLoginButton({
    required this.text,
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: OutlinedButton.icon(
        icon: FaIcon(icon, color: color),
        label: Text(text),
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: color.withOpacity(0.5)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
