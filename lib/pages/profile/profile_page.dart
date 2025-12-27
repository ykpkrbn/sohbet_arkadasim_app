import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../settings/settings_page.dart';
import 'profile_controller.dart';
import 'profile_delete/profile_delete_page.dart';
import 'profile_edit/profile_edit_page.dart';
import 'profile_password/profile_password_page.dart';

class ProfilePage extends StatelessWidget {
  ProfilePage({super.key});

  final ProfileController controller = Get.put(ProfileController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Profilim"),
        actions: [
          IconButton(
            onPressed: () {
              Get.to(() => SettingsPage());
            },
            icon: Icon(Icons.settings),
          ),
          IconButton(
            onPressed: () async{
              await controller.logout();
            },
            icon: Icon(Icons.logout),
          ),
        ],
      ),
      body: Obx(() {
        final user = controller.myUser.value;

        if (user == null) {
          return const Center(child: CircularProgressIndicator());
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              /// --------------------------------------------------
              /// PROFIL FOTO + İSİM
              /// --------------------------------------------------
              _ProfileHeader(
                photoUrl: user.profileImageUrl ?? '',
                name: user.nickname ?? user.name,
                email: user.email,
              ),

              const SizedBox(height: 30),

              /// --------------------------------------------------
              /// BİLGİ KARTI
              /// --------------------------------------------------
              _InfoCard(
                title: "Hesap Bilgileri",
                children: [
                  _InfoTile(
                    icon: Icons.person,
                    label: "Adı Soyadı",
                    value: user.name,
                  ),
                  _InfoTile(
                    icon: Icons.person_outline,
                    label: "Kullanıcı ID",
                    value: user.id,
                  ),
                  _InfoTile(
                    icon: Icons.email_outlined,
                    label: "E-posta",
                    value: user.email ?? "Bilinmiyor",
                  ),
                  _InfoTile(
                    icon: Icons.access_time,
                    label: "Oluşturulma",
                    value: controller.formatDate(user.createdAt),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              /// --------------------------------------------------
              /// AYARLAR
              /// --------------------------------------------------
              _InfoCard(
                title: "Ayarlar",
                children: [
                  _ActionTile(
                    icon: Icons.edit,
                    text: "Profili Düzenle",
                    onTap: () {
                      Get.to(()=> ProfileEditPage(user: user));
                    },
                  ),

                  if(user.provider == 'email')
                  _ActionTile(
                    icon: Icons.lock_outline,
                    text: "Şifre Değiştir",
                    onTap: () {
                      Get.to(() => const ProfilePasswordPage());
                    },
                  ),


                  _ActionTile(
                    icon: Icons.delete_forever,
                    text: "Profili Sil",
                    onTap: () {
                      Get.to(() => const ProfileDeletePage());
                    },
                  ),


                ],
              ),

              const SizedBox(height: 30),

              /// --------------------------------------------------
              /// ÇIKIŞ / HESABI BAĞLA
              /// --------------------------------------------------
              SizedBox(
                width: double.infinity,
                child: Obx(() {
                  if (controller.isLoading.value) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  // 🔥 ANONİM KULLANICI
                  if (user.provider == 'anonymous') {
                    return ElevatedButton.icon(
                      icon: const Icon(Icons.link),
                      label: const Text("Hesabını Bağla"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Get.theme.colorScheme.primary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () {
                        controller.goToLinkAccount();
                      },
                    );
                  }

                  // 🔐 NORMAL KULLANICI
                  return ElevatedButton.icon(
                    icon: const Icon(Icons.logout),
                    label: const Text("Çıkış Yap"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: controller.logout,
                  );
                }),
              ),

            ],
          ),
        );
      }),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final String? photoUrl;
  final String name;
  final String email;

  const _ProfileHeader({
    required this.photoUrl,
    required this.name,
    required this.email,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          radius: 50,
          backgroundColor: Theme.of(context).colorScheme.primary.withAlpha(40),
          backgroundImage: photoUrl != null && photoUrl!.isNotEmpty
              ? NetworkImage(photoUrl!)
              : null,
          child: photoUrl == null || photoUrl!.isEmpty
              ? const Icon(Icons.person, size: 50)
              : null,
        ),
        const SizedBox(height: 12),
        Text(name, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(email, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _InfoCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      subtitle: Text(value),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(text),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
