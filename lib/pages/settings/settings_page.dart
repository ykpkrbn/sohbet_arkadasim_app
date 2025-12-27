import 'package:flutter/material.dart';
import 'package:sohbet_arkadasim_app/utils/theme/theme_select_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Ayarlar')),

      body: Column(children: [

        ThemeSelectPage(),
      ]),
    );
  }
}
