import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../config/constants.dart';
import '../../widgets/info_header.dart';
import '../../widgets/history_graph.dart';
import '../../../services/repository_service.dart';

class EnduranceRunScreen extends StatefulWidget {
  const EnduranceRunScreen({super.key});

  @override
  State<EnduranceRunScreen> createState() => _EnduranceRunScreenState();
}

class _EnduranceRunScreenState extends State<EnduranceRunScreen> {
  final _distanceController = TextEditingController();
  final RepositoryService _repo = RepositoryService();
  bool _isLoading = false;
  List<Map<String, dynamic>> _data = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final data = await _repo.getMeasurements('endurance_6min');
    if (mounted) setState(() => _data = data);
  }

  Future<void> _saveResult() async {
    if (_distanceController.text.isEmpty) return;
    setState(() => _isLoading = true);

    try {
      final int distance = int.parse(_distanceController.text);
      await _repo.saveMeasurement('endurance_6min', {
        'distance': distance,
        'formattedDate': DateFormat('dd.MM').format(DateTime.now()),
      });
      _distanceController.clear();
      await _loadData();
      if(mounted) FocusScope.of(context).unfocus();
    } catch(e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Xatolik")));
    } finally {
      if(mounted) setState(() => _isLoading = false);
    }
  }

  void _deleteRecord(String docId) async {
    bool confirm = await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("O'chirish"),
        content: const Text("O'chirilsinmi?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("YO'Q")),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text("HA", style: TextStyle(color: Colors.red))),
        ],
      ),
    ) ?? false;

    if (confirm) {
      await _repo.deleteMeasurement('endurance_6min', docId);
      _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final points = _data.map((d) => (d['distance'] as num).toDouble()).toList();
    final labels = _data.map((d) => d['formattedDate'] as String).toList();
    final reversedDocs = _data.reversed.toList();

    return Scaffold(
      backgroundColor: kTuruncuColor,
      appBar: AppBar(
        title: Text("menu_endurance".tr()),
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
                      title: "6 DAQIQALIK YUGURISH",
                      description: "Bu test umumiy chidamlilikni aniqlash uchun ishlatiladi. 6 daqiqada maksimal masofani bosib o'tish. Yurak-qon tomir tizimining holatini ko'rsatadi.",
                      icon: Icons.directions_run,
                    ),

                    if (points.isNotEmpty)
                      HistoryGraph(dataPoints: points, labels: labels, title: "Masofa (metr)", color: Colors.green),

                    Container(
                      margin: const EdgeInsets.all(16),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _distanceController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: "Masofa (Metr)", hintText: "1600", border: OutlineInputBorder(), suffixText: "m"),
                            ),
                          ),
                          const SizedBox(width: 10),
                          FloatingActionButton(
                            onPressed: _isLoading ? null : _saveResult,
                            backgroundColor: kTuruncuColor,
                            child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Icon(Icons.check, color: Colors.white),
                          )
                        ],
                      ),
                    ),

                    if (reversedDocs.isNotEmpty) ...[
                      const Padding(
                        padding: EdgeInsets.all(16),
                        child: Align(alignment: Alignment.centerLeft, child: Text("TARIX", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey))),
                      ),
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: reversedDocs.length,
                        separatorBuilder: (c,i) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final data = reversedDocs[index];
                          return Card(
                            color: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                            child: ListTile(
                              leading: const CircleAvatar(backgroundColor: Colors.green, child: Icon(Icons.directions_run, color: Colors.white)),
                              title: Text("${data['distance']} metr", style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text(data['formattedDate']),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete, color: Colors.redAccent),
                                onPressed: () => _deleteRecord(data['id']),
                              ),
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

