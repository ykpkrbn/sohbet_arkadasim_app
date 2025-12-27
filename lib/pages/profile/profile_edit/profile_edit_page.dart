import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sohbet_arkadasim_app/widgets/txt_form_field.dart';

import '../../user/user/user_model.dart';
import 'profile_edit_controller.dart';

class ProfileEditPage extends StatelessWidget {
  final AppUserModel user;

  const ProfileEditPage({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ProfileEditController(user: user));

    return Scaffold(
      appBar: AppBar(
        title: const Text("Profili Düzenle"),
        actions: [
          Obx(
            () => controller.isLoading.value
                ? const Padding(
                    padding: EdgeInsets.all(16),
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : IconButton(
                    icon: const Icon(Icons.check),
                    onPressed: controller.saveProfile,
                  ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            CircleAvatar(
              radius: 50,
              backgroundColor: Theme.of(context).colorScheme.primary.withAlpha(40),
              backgroundImage: user.profileImageUrl != null && user.profileImageUrl!.isNotEmpty
                  ? NetworkImage(user.profileImageUrl!)
                  : null,
              child: user.profileImageUrl == null || user.profileImageUrl!.isEmpty
                  ? const Icon(Icons.person, size: 50)
                  : null,
            ),

            TextButton(
              onPressed: () {
                // TODO: Upload profile photo
                Get.snackbar("Resim Ekleme Başarısız", "Geliştirilme Sürecinde");
              },
              child: const Text("Fotoğrafı Değiştir"),
            ),

            const SizedBox(height: 30),

            /// ADI
            MyTextFormfield(
              controller: controller.nameController,
              labelText: "Adı Soyadı",
              prefixIcon: Icon(Icons.person_outline),
            ),

            const SizedBox(height: 16),

            /// KULLANICI ADI
            MyTextFormfield(
              controller: controller.userNameController,
              labelText: "Kullanıcı Adı",
              prefixIcon: Icon(Icons.person_outline),
            ),

            const SizedBox(height: 40),

            /// KAYDET BUTONU
            Obx(
              () => SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: controller.isLoading.value
                      ? null
                      : controller.saveProfile,
                  child: controller.isLoading.value
                      ? const CircularProgressIndicator()
                      : const Text("Kaydet"),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
