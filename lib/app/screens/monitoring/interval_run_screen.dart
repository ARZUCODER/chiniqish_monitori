import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../config/constants.dart';
import '../../widgets/info_header.dart';
import '../../widgets/history_graph.dart';
import '../../../services/repository_service.dart';

class IntervalRunScreen extends StatefulWidget {
  const IntervalRunScreen({super.key});

  @override
  State<IntervalRunScreen> createState() => _IntervalRunScreenState();
}

class _IntervalRunScreenState extends State<IntervalRunScreen> {
  final List<TextEditingController> _controllers = List.generate(5, (_) => TextEditingController());
  final RepositoryService _repo = RepositoryService();
  bool _isLoading = false;
  double _calculatedAverage = 0.0;
  List<Map<String, dynamic>> _data = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final data = await _repo.getMeasurements('interval_results');
    if (mounted) setState(() => _data = data);
  }

  void _calculate() {
    double sum = 0;
    int count = 0;
    for (var c in _controllers) {
      if (c.text.isNotEmpty) {
        sum += double.tryParse(c.text) ?? 0;
        count++;
      }
    }
    setState(() {
      _calculatedAverage = count == 5 ? sum / 5 : 0.0;
    });
  }

  Future<void> _saveData() async {
    if (_calculatedAverage == 0) return;
    setState(() => _isLoading = true);

    try {
      await _repo.saveMeasurement('interval_results', {
        'runs': _controllers.map((c) => double.parse(c.text)).toList(),
        'average': double.parse(_calculatedAverage.toStringAsFixed(2)),
        'formattedDate': DateFormat('dd.MM').format(DateTime.now()),
      });

      for (var c in _controllers) c.clear();
      _calculatedAverage = 0.0;
      await _loadData();
      if(mounted) FocusScope.of(context).unfocus();
    } catch (e) {
      // Error
    } finally {
      if (mounted) setState(() => _isLoading = false);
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
      await _repo.deleteMeasurement('interval_results', docId);
      _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final points = _data.map((d) => (d['average'] as num).toDouble()).toList();
    final labels = _data.map((d) => d['formattedDate'] as String).toList();
    final reversedDocs = _data.reversed.toList();

    return Scaffold(
      backgroundColor: kTuruncuColor,
      appBar: AppBar(
        title: Text("menu_rsa".tr()),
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
                      title: "RSA TESTI",
                      description: "5 marta 30m masofaga takroriy yugurish amalga oshiriladi, har bir takroriy yugurishdan so'ng 30 soniyagacha dam olinadi.5 ta takroriy yugurishning o'rtacha qiymati monitoring qilib boriladi.",
                      icon: Icons.flash_on,
                    ),

                    if (points.isNotEmpty)
                      HistoryGraph(dataPoints: points, labels: labels, title: "O'rtacha vaqt (sek)", color: Colors.orange),

                    Container(
                      margin: const EdgeInsets.all(16),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
                      child: Column(
                        children: [
                          const Text("5 x 30m (Sekund)", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey)),
                          const SizedBox(height: 15),
                          ...List.generate(5, (index) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Row(
                                children: [
                                  Container(
                                    width: 30,
                                    height: 30,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(color: kTuruncuColor.withOpacity(0.1), shape: BoxShape.circle),
                                    child: Text("${index + 1}", style: const TextStyle(fontWeight: FontWeight.bold, color: kTuruncuColor)),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: TextField(
                                      controller: _controllers[index],
                                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                      decoration: InputDecoration(
                                        hintText: "4.2",
                                        filled: true,
                                        fillColor: Colors.grey[100],
                                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                                      ),
                                      onChanged: (_) => _calculate(),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                          const SizedBox(height: 15),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text("O'rtacha:", style: TextStyle(color: Colors.grey)),
                                  Text("${_calculatedAverage.toStringAsFixed(2)} sek", style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: kTuruncuColor)),
                                ],
                              ),
                              ElevatedButton(
                                onPressed: _isLoading ? null : _saveData,
                                style: ElevatedButton.styleFrom(backgroundColor: kTuruncuColor),
                                child: const Text("SAQLASH", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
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
                              leading: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: kTuruncuColor.withOpacity(0.1), shape: BoxShape.circle), child: const Icon(Icons.flash_on, color: kTuruncuColor, size: 20)),
                              title: Text("${data['average']} sek", style: const TextStyle(fontWeight: FontWeight.bold)),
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
