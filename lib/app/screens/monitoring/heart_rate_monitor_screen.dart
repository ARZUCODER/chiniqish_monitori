import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../config/constants.dart';
import '../../widgets/info_header.dart';
import '../../widgets/history_graph.dart';
import '../../../services/repository_service.dart';

class HeartRateMonitorScreen extends StatefulWidget {
  const HeartRateMonitorScreen({super.key});

  @override
  State<HeartRateMonitorScreen> createState() => _HeartRateMonitorScreenState();
}

class _HeartRateMonitorScreenState extends State<HeartRateMonitorScreen> {
  final TextEditingController _bpmController = TextEditingController();
  final RepositoryService _repo = RepositoryService();
  bool _isLoading = false;

  // Tavsiya matni va rangi
  String? _recommendationTitle;
  String? _recommendationBody;
  Color _recommendationColor = Colors.green;

  @override
  void dispose() {
    _bpmController.dispose();
    super.dispose();
  }

  Future<void> _addRecord() async {
    if (_bpmController.text.isEmpty) return;
    setState(() {
      _isLoading = true;
      _recommendationTitle = null; // Eskisini tozalash
    });

    try {
      int bpm = int.parse(_bpmController.text);

      // 1. Ma'lumotni saqlash (Cheklovsiz)
      await _repo.saveMeasurement('heart_rate', {
        'bpm': bpm,
        'formattedDate': DateFormat('dd.MM HH:mm').format(DateTime.now()), // Soatni ham qo'shdik, chunki kuniga ko'p marta kiritiladi
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      });

      // 2. Yangi ma'lumotlar ro'yxatini olish va tahlil qilish
      List<Map<String, dynamic>> allData = await _repo.getMeasurements('heart_rate');
      _analyzeTrend(allData);

      _bpmController.clear();

      // Klaviaturani yopish
      if (mounted) FocusScope.of(context).unfocus();

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Xatolik yuz berdi. Iltimos raqam kiriting.")),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Yurak urishi dinamikasini tahlil qilish funksiyasi
  void _analyzeTrend(List<Map<String, dynamic>> data) {
    if (data.length < 2) return;

    // Ro'yxat odatda sana bo'yicha saralangan keladi (eskidan yangiga).
    // Bizga oxirgi elementlar kerak.
    final latest = data.last;
    final int currentBpm = latest['bpm'];

    // Oxirgi 3 ta natijani olamiz (agar bor bo'lsa)
    List<Map<String, dynamic>> lastThree = [];
    if (data.length >= 3) {
      lastThree = data.sublist(data.length - 3);
    } else {
      lastThree = data;
    }

    String title = "";
    String body = "";
    Color color = Colors.green;
    bool showDialogFlag = false;

    // --- ALGORITM ---

    // 1. Keskin oshish (Oldingisiga nisbatan 15+ ga oshsa)
    if (data.length >= 2) {
      int prevBpm = data[data.length - 2]['bpm'];
      if (currentBpm > prevBpm + 15) {
        title = "DIQQAT! KESKIN OSHISH";
        body = "Yurak urishi oldingi o'lchovdan keskin oshib ketdi ($prevBpm -> $currentBpm). Bu kuchli stress yoki kasallik belgisi bo'lishi mumkin. Mashg'ulotni to'xtatib, dam olish tavsiya etiladi.";
        color = Colors.red;
        showDialogFlag = true;
      }
    }

    // 2. Ketma-ket 3 marta oshish (Trend)
    if (!showDialogFlag && lastThree.length == 3) {
      int val1 = lastThree[0]['bpm']; // Eng eskisi (3 ta ichida)
      int val2 = lastThree[1]['bpm'];
      int val3 = lastThree[2]['bpm']; // Eng yangisi

      // Agar o'sish tendensiyasi bo'lsa: 60 -> 68 -> 75
      if (val3 > val2 && val2 > val1) {
        title = "TOLIQISH ALOMATLARI";
        body = "Pulsingiz oxirgi 3 ta o'lchovda muttasil oshyapti ($val1 -> $val2 -> $val3). Organizm tiklanishga ulgurmayotgan bo'lishi mumkin. Yuklamani kamaytiring.";
        color = Colors.orange;
        showDialogFlag = true;
      }

      // Agar pasayish tendensiyasi bo'lsa (lekin norma ichida bo'lmasa): 90 -> 70 -> 50
      else if (val3 < val2 && val2 < val1 && (val1 - val3) > 15) {
        title = "PULS TUSHYAPTI";
        body = "Pulsingiz tez tushyapti. Agar o'zingizni holsiz his qilsangiz, shifokor bilan maslahatlashing. Sportchilar uchun bu ba'zan yaxshi tiklanish belgisi ham bo'lishi mumkin.";
        color = Colors.blue;
        showDialogFlag = true;
      }
    }

    // Natijani ko'rsatish
    if (showDialogFlag && mounted) {
      _showRecommendationDialog(title, body, color);
    } else {
      // Agar hammasi joyida bo'lsa
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Natija saqlandi. Holatingiz barqaror."), backgroundColor: Colors.green),
        );
      }
    }
  }

  void _showRecommendationDialog(String title, String body, Color color) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: color),
            const SizedBox(width: 10),
            Expanded(child: Text(title, style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.bold))),
          ],
        ),
        content: Text(body, style: const TextStyle(fontSize: 16, height: 1.5)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("TUSHUNARLI", style: TextStyle(fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  void _deleteRecord(String docId) async {
    bool confirm = await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text("O'chirish"),
        content: const Text("Bu natijani o'chirmoqchimisiz?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("YO'Q")),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text("HA", style: TextStyle(color: Colors.red))),
        ],
      ),
    ) ?? false;

    if (confirm) {
      await _repo.deleteMeasurement('heart_rate', docId);
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kTuruncuColor,
      appBar: AppBar(
        title: Text("menu_heart_rate".tr()),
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
                      title: "YURAK URISH CHASTOTASI (YUCH)",
                      description: "Yurak urishini muntazam o'lchash organizmning tiklanish darajasini aniqlashga yordam beradi. Agar YUCH ketma-ket oshib borsa, bu toliqish belgisidir.",
                      icon: Icons.favorite,
                    ),

                    FutureBuilder<List<Map<String, dynamic>>>(
                      future: _repo.getMeasurements('heart_rate'),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) return const Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator());

                        final docs = snapshot.data!;
                        final points = docs.map((d) => (d['bpm'] as int).toDouble()).toList();
                        // Grafikka sig'ishi uchun faqat oxirgi 10-15 ta ma'lumotni chiqarish maqsadga muvofiq,
                        // lekin hozircha hammasini chiqaramiz.
                        final labels = docs.map((d) => d['formattedDate'] as String? ?? '').toList();

                        final reversedDocs = docs.reversed.toList();

                        return Column(
                          children: [
                            if (points.isNotEmpty)
                              HistoryGraph(dataPoints: points, labels: labels, title: "YUCH Dinamikasi", color: Colors.red),

                            // Kiritish maydoni
                            Container(
                              margin: const EdgeInsets.all(16),
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text("Yangi natija kiritish:", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: TextField(
                                          controller: _bpmController,
                                          keyboardType: TextInputType.number,
                                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                                          decoration: InputDecoration(
                                              labelText: "YUCH (zarba/daq)",
                                              hintText: "Masalan: 65",
                                              prefixIcon: const Icon(Icons.favorite_border, color: Colors.red),
                                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                                              filled: true,
                                              fillColor: Colors.grey[50]
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 15),
                                      SizedBox(
                                        height: 60,
                                        width: 60,
                                        child: ElevatedButton(
                                          onPressed: _isLoading ? null : _addRecord,
                                          style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.red,
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                                              padding: EdgeInsets.zero,
                                              elevation: 5
                                          ),
                                          child: _isLoading
                                              ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                                              : const Icon(Icons.add, color: Colors.white, size: 30),
                                        ),
                                      )
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  const Text(
                                    "* Kun davomida bir necha marta kiritishingiz mumkin (masalan: ertalab va mashg'ulotdan keyin).",
                                    style: TextStyle(fontSize: 12, color: Colors.grey),
                                  )
                                ],
                              ),
                            ),

                            // Tarix ro'yxati
                            if (reversedDocs.isNotEmpty) ...[
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text("TARIX", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                                    Text("${reversedDocs.length} ta yozuv", style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                  ],
                                ),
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
                                    elevation: 2,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                                    child: ListTile(
                                      leading: Container(
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), shape: BoxShape.circle),
                                        child: const Icon(Icons.favorite, color: Colors.red),
                                      ),
                                      title: Text("${data['bpm']} bpm", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                                      subtitle: Text(data['formattedDate'] ?? "", style: const TextStyle(fontWeight: FontWeight.w500)),
                                      trailing: IconButton(
                                        icon: const Icon(Icons.delete_outline, color: Colors.grey),
                                        onPressed: () => _deleteRecord(data['id']),
                                      ),
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(height: 30),
                            ]
                          ],
                        );
                      },
                    ),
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