import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../config/app_theme.dart';

class PhysicalInputScreen extends StatefulWidget {
  const PhysicalInputScreen({super.key});

  @override
  State<PhysicalInputScreen> createState() => _PhysicalInputScreenState();
}

class _PhysicalInputScreenState extends State<PhysicalInputScreen> {
  final _run100mController = TextEditingController();
  final _run1kmController = TextEditingController();
  final _run3kmController = TextEditingController();
  bool _isLoading = false;

  Future<void> _saveResults() async {
    setState(() => _isLoading = true);
    final user = FirebaseAuth.instance.currentUser;

    try {
      final data = {
        'run_100m': double.tryParse(_run100mController.text) ?? 0.0,
        'run_1000m': _run1kmController.text,
        'run_3200m': _run3kmController.text,
        'updated_at': FieldValue.serverTimestamp(),
      };

      await FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .collection('physical_results')
          .doc('latest')
          .set(data, SetOptions(merge: true));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Natijalar saqlandi!")),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("$e")));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Jismoniy Nazorat")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text(
                      "Yugurish Natijalari",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: _run100mController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: "100 metr (soniya)",
                        suffixText: "sek",
                        hintText: "Masalan: 13.5",
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _run1kmController,
                      keyboardType: TextInputType.datetime,
                      decoration: const InputDecoration(
                        labelText: "1000 metr (vaqt)",
                        hintText: "3:45",
                        helperText: "Daqiqa:Soniya formatida",
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _run3kmController,
                      keyboardType: TextInputType.datetime,
                      decoration: const InputDecoration(
                        labelText: "3200 metr (vaqt)",
                        hintText: "12:30",
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isLoading ? null : _saveResults,
                icon: const Icon(Icons.save),
                label: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("NATIJALARNI SAQLASH"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}