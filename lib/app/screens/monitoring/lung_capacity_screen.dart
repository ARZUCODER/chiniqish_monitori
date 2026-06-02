import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../config/constants.dart';
import '../../widgets/info_header.dart';
import '../../widgets/history_graph.dart';
import '../../../services/repository_service.dart';

class LungCapacityScreen extends StatefulWidget {
  const LungCapacityScreen({super.key});

  @override
  State<LungCapacityScreen> createState() => _LungCapacityScreenState();
}

class _LungCapacityScreenState extends State<LungCapacityScreen> {
  final _volumeController = TextEditingController();
  final RepositoryService _repo = RepositoryService();
  bool _isLoading = false;
  List<Map<String, dynamic>> _data = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final data = await _repo.getMeasurements('lung_capacity');
    if (mounted) {
      setState(() {
        _data = data;
      });
    }
  }

  Future<void> _saveData() async {
    if (_volumeController.text.isEmpty) return;

    setState(() => _isLoading = true);

    try {
      final double volume = double.parse(_volumeController.text.replaceAll(',', '.'));
      final formattedDate = DateFormat('dd.MM.yyyy').format(DateTime.now());

      await _repo.saveMeasurement('lung_capacity', {
        'volume': volume,
        'formattedDate': formattedDate,
        'monthStr': DateFormat('yyyy-MM').format(DateTime.now()),
      });

      _volumeController.clear();
      await _loadData();
      if (mounted) FocusScope.of(context).unfocus();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Xatolik")));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _deleteRecord(String docId) async {
    bool confirm = await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("O'chirish"),
        content: const Text("Haqiqatan ham o'chirmoqchimisiz?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("YO'Q")),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text("HA", style: TextStyle(color: Colors.red))),
        ],
      ),
    ) ?? false;

    if (confirm) {
      await _repo.deleteMeasurement('lung_capacity', docId);
      _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final points = _data.map((d) => (d['volume'] as num).toDouble()).toList();
    final labels = _data.map((d) => d['formattedDate'] as String? ?? "").toList();
    final reversedDocs = _data.reversed.toList();

    return Scaffold(
      backgroundColor: kTuruncuColor,
      appBar: AppBar(
        title: Text("menu_lung_capacity".tr()),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: Color(0xFFF5F5F5),
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const InfoHeader(
                      title: "O'PKANING TIRIKLIK SIG'IMI",
                      description: "Oyiga bir marta o'lchanadi. O'pkaning chiniqqanlik darajasini monitoring qilib boradi.",
                    ),

                    if (points.isNotEmpty)
                      HistoryGraph(dataPoints: points, labels: labels, title: "O'pka sig'imi (Litr)", color: Colors.blueAccent),

                    Container(
                      margin: const EdgeInsets.all(16),
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Natijani kiriting", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _volumeController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(labelText: "Litr (L)", hintText: "3.5", border: OutlineInputBorder()),
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            height: 55,
                            child: ElevatedButton.icon(
                              onPressed: _isLoading ? null : _saveData,
                              style: ElevatedButton.styleFrom(backgroundColor: kTuruncuColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                              icon: _isLoading ? const SizedBox.shrink() : const Icon(Icons.save, color: Colors.white),
                              label: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text("SAQLASH", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                            ),
                          )
                        ],
                      ),
                    ),

                    if (reversedDocs.isNotEmpty) ...[
                      const Padding(
                        padding: EdgeInsets.all(16),
                        child: Align(alignment: Alignment.centerLeft, child: Text("TARIX", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey))),
                      ),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: reversedDocs.length,
                        itemBuilder: (context, index) {
                          final data = reversedDocs[index];
                          return Card(
                            color: Colors.white,
                            margin: const EdgeInsets.only(bottom: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                            child: ListTile(
                              leading: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.blueAccent.withOpacity(0.1), shape: BoxShape.circle), child: const Icon(Icons.water_drop, color: Colors.blueAccent)),
                              title: Text("${data['volume']} Litr", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                              subtitle: Text(data['formattedDate'] ?? "", style: const TextStyle(color: Colors.grey)),
                              trailing: IconButton(icon: const Icon(Icons.delete, color: Colors.redAccent), onPressed: () => _deleteRecord(data['id'])),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 30),
                    ]
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

