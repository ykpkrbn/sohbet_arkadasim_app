import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'bottom_nav_controller.dart';

class BottomNavRoot extends StatelessWidget {
  const BottomNavRoot({super.key});

  @override
  Widget build(BuildContext context) {
    final BottomNavController ctrl = Get.put(BottomNavController());

    return Obx(() {
      return Scaffold(
        body: IndexedStack(
          index: ctrl.currentIndex.value,
          children: ctrl.pages,
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: ctrl.currentIndex.value,
          onTap: ctrl.changeIndex,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Ana'),
            BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Ara'),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
          ],
        ),
      );
    });
  }
}
