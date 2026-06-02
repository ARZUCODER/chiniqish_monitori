import 'package:flutter/material.dart';
import '../../../config/constants.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text("Yordam"), backgroundColor: kTuruncuColor, foregroundColor: Colors.white),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: const [
          ExpansionTile(
            title: Text("Ilova qanday ishlaydi?"),
            children: [
              Padding(
                padding: EdgeInsets.all(16.0),
                child: Text("Bu ilova sportchilarning jismoniy holatini monitoring qilish, mashg'ulot rejalarini kuzatish va tahlil qilish uchun mo'ljallangan."),
              )
            ],
          ),
          ExpansionTile(
            title: Text("Ballar qanday hisoblanadi?"),
            children: [
              Padding(
                padding: EdgeInsets.all(16.0),
                child: Text("Yugurish va test natijalari maxsus algoritm asosida 0 dan 100 ballgacha baholanadi."),
              )
            ],
          ),
          ExpansionTile(
            title: Text("Admin bilan qanday bog'lanaman?"),
            children: [
              Padding(
                padding: EdgeInsets.all(16.0),
                child: Text("Sozlamalar bo'limidan admin rejimiga o'tishingiz yoki qo'llab-quvvatlash xizmatiga yozishingiz mumkin."),
              )
            ],
          ),
        ],
      ),
    );
  }
}