import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../config/constants.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text("terms_conditions".tr()),
        backgroundColor: kTuruncuColor,
        iconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
                "terms_conditions".tr().toUpperCase(),
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: kTuruncuColor)
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.grey.shade200)
              ),
              child: Text(
                "terms_text".tr(), // <--- Asosiy o'zgarish shu yerda
                style: const TextStyle(fontSize: 15, height: 1.6, color: Colors.black87),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}