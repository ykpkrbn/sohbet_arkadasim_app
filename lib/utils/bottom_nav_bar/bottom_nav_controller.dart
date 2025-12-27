import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:sohbet_arkadasim_app/pages/home/home_page.dart';
import 'package:sohbet_arkadasim_app/pages/profile/profile_page.dart';
import 'package:sohbet_arkadasim_app/pages/search/search_page.dart';

class BottomNavController extends GetxController {
  // Seçili index
  final RxInt currentIndex = 0.obs;

  // Görünmesi istenen sayfalar
  final List<Widget> pages = [const HomePage(), SearchPage(), ProfilePage()];

  void changeIndex(int idx) {
    if (idx == currentIndex.value) return;
    currentIndex.value = idx;
  }
}
