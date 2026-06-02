import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../config/constants.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text("privacy_policy".tr()),
        backgroundColor: kTuruncuColor,
        iconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Sarlavha
            Text(
              "SAN.GAY-1",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.grey[800]),
            ),
            const SizedBox(height: 10),
            Text(
              "privacy_last_updated".tr(args: ["23.02.2026"]), // Sana
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
            const SizedBox(height: 20),

            // Asosiy Matn (HTML formatda emas, oddiy matn sifatida JSONdan keladi)
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Text(
                "privacy_text".tr(),
                style: const TextStyle(fontSize: 15, height: 1.6, color: Colors.black87),
              ),
            ),
            const SizedBox(height: 30),

            // Bog'lanish qismi
            Text("contact_us".tr(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 5),
            const Text("Email: support@arzucoder.com", style: TextStyle(color: Colors.blue)),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}