import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:easy_localization/easy_localization.dart';
import 'dart:ui';
// Quyidagi importlar sizning loyihangizdagi fayllar bo'lishi kerak
import '../../../config/constants.dart';
import '../../widgets/info_header.dart';
import '../../widgets/history_graph.dart';
import '../../../services/repository_service.dart';

class BreathHoldingScreen extends StatefulWidget {
  const BreathHoldingScreen({super.key});

  @override
  State<BreathHoldingScreen> createState() => _BreathHoldingScreenState();
}

class _BreathHoldingScreenState extends State<BreathHoldingScreen> {
  final RepositoryService _repo = RepositoryService();
  final TextEditingController _minCtrl = TextEditingController();
  final TextEditingController _secCtrl = TextEditingController();
  final TextEditingController _ageCtrl = TextEditingController();

  final Stopwatch _stopwatch = Stopwatch();
  Timer? _timer;
  String _formattedTime = "00:00";
  bool _isTimerMode = true;

  String _gender = "Erkak"; // Boshlang'ich qiymat
  bool _isLoading = false;
  List<Map<String, dynamic>> _data = [];

  @override
  void initState() {
    super.initState();
    _loadData();
    _loadUserData();
  }

  @override
  void dispose() {
    _stopwatch.stop();
    _timer?.cancel();
    _minCtrl.dispose();
    _secCtrl.dispose();
    _ageCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final data = await _repo.getMeasurements('stange_test');
    if (mounted) setState(() => _data = data);
  }

  Future<void> _loadUserData() async {
    final profile = await _repo.getUserProfile();
    if (profile != null) {
      if (mounted) {
        setState(() {
          String g = profile['gender'] ?? 'gender_male';
          _gender = g.contains('male') ? "Erkak" : "Ayol";
          if (profile['birthDate'] != null) {
            DateTime birthDate =
            DateTime.fromMillisecondsSinceEpoch(profile['birthDate']);
            _ageCtrl.text = (DateTime.now().year - birthDate.year).toString();
          }
        });
      }
    }
  }

  void _toggleTimer() {
    if (_stopwatch.isRunning) {
      _stopwatch.stop();
      _timer?.cancel();
      int totalSeconds = _stopwatch.elapsed.inSeconds;
      int minutes = totalSeconds ~/ 60;
      int seconds = totalSeconds % 60;
      _minCtrl.text = minutes.toString();
      _secCtrl.text = seconds.toString();
      setState(() {});
    } else {
      _stopwatch.reset();
      _minCtrl.clear();
      _secCtrl.clear();
      _stopwatch.start();
      _timer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
        if (!mounted) return;
        setState(() {
          int totalSeconds = _stopwatch.elapsed.inSeconds;
          int minutes = totalSeconds ~/ 60;
          int seconds = totalSeconds % 60;
          _formattedTime =
          "${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}";
        });
      });
    }
  }

  Map<String, dynamic> _evaluateResult(int totalSeconds, int age) {
    String grade = "";
    Color color = Colors.grey;

    if (age >= 7 && age <= 12) {
      if (totalSeconds > 45) {
        grade = "A'LO";
        color = Colors.green;
      } else if (totalSeconds >= 35) {
        grade = "YAXSHI";
        color = Colors.blue;
      } else if (totalSeconds >= 20) {
        grade = "QONIQARLI";
        color = Colors.orange;
      } else {
        grade = "QONIQARSIZ";
        color = Colors.red;
      }
    } else {
      if (_gender == "Erkak") {
        if (totalSeconds >= 60) {
          grade = "A'LO";
          color = Colors.green;
        } else if (totalSeconds >= 45) {
          grade = "YAXSHI";
          color = Colors.blue;
        } else if (totalSeconds >= 35) {
          grade = "QONIQARLI";
          color = Colors.orange;
        } else {
          grade = "QONIQARSIZ";
          color = Colors.red;
        }
      } else {
        if (totalSeconds >= 50) {
          grade = "A'LO";
          color = Colors.green;
        } else if (totalSeconds >= 35) {
          grade = "YAXSHI";
          color = Colors.blue;
        } else if (totalSeconds >= 25) {
          grade = "QONIQARLI";
          color = Colors.orange;
        } else {
          grade = "QONIQARSIZ";
          color = Colors.red;
        }
      }
    }
    return {'grade': grade, 'color': color};
  }

  Future<void> _saveResult() async {
    if (_stopwatch.isRunning) _toggleTimer();

    if (_isTimerMode && _stopwatch.elapsedMilliseconds == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Avval taymerni ishga tushiring!")));
      return;
    }

    if (_minCtrl.text.isEmpty && _secCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Vaqtni kiriting!")));
      return;
    }

    setState(() => _isLoading = true);

    int min = int.tryParse(_minCtrl.text) ?? 0;
    int sec = int.tryParse(_secCtrl.text) ?? 0;
    int age = int.tryParse(_ageCtrl.text) ?? 18;
    int totalSeconds = (min * 60) + sec;

    final evaluation = _evaluateResult(totalSeconds, age);

    try {
      await _repo.saveMeasurement('stange_test', {
        'minutes': min,
        'seconds': sec,
        'totalSeconds': totalSeconds,
        'age': age,
        'rating': evaluation['grade'],
        'formattedDate': DateFormat('dd.MM.yyyy').format(DateTime.now()),
      });

      _minCtrl.clear();
      _secCtrl.clear();
      _formattedTime = "00:00";
      _stopwatch.reset();
      await _loadData();

      if (mounted) {
        FocusScope.of(context).unfocus();
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text("Natija: ${evaluation['grade']}"),
            backgroundColor: evaluation['color']));
      }
    } catch (e) {
      // error
      debugPrint("Xatolik: $e");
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
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text("YO'Q")),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text("HA", style: TextStyle(color: Colors.red))),
        ],
      ),
    ) ??
        false;

    if (confirm) {
      await _repo.deleteMeasurement('stange_test', docId);
      _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final points =
    _data.map((d) => (d['totalSeconds'] as int? ?? 0).toDouble()).toList();
    final labels =
    _data.map((d) => (d['formattedDate'] as String? ?? '')).toList();
    final reversedDocs = _data.reversed.toList();

    return Scaffold(
      backgroundColor: kTuruncuColor,
      appBar: AppBar(
        title: Text("menu_stange".tr()),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: const TextStyle(
            color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Color(0xFFF5F5F5),
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 30),
                child: Column(
                  children: [
                    // --- TUZATILGAN QISM BOSHLANDI ---
                    const InfoHeader(
                      title: "STANGE TESTI HAQIDA",
                      description:
                      """Stange sinamasi — bu organizmning kislorod yetishmovchiligi (gipoksiya)ga chidamliligini hamda yurak-qon tomir va nafas olish tizimlarining funksional holatini baholovchi klassik usuldir. Ushbu test o‘pkaning tiriklik sig‘imi va qon aylanish tizimining zaxira imkoniyatlarini aniqlashga yordam beradi. Sinamani haftada bir marta, tinch holatda (bazal sharoitda) o‘tkazish tavsiya etiladi.

⚠ DIQQAT: Xavfsizlik choralari
Stange sinamasi yurak va qon tomir tizimiga yuklama beradi. Shu bois gipertoniya, yurak yoki nafas yo‘llari kasalliklari, holsizlik hamda homiladorlikda ushbu testni bajarish qat’iyan taqiqlanadi. Agar jarayonda o‘zingizni yomon his qilsangiz, sinamani darhol to‘xtating!""",
                      icon: Icons.timer,
                    ),
                    // --- TUZATILGAN QISM TUGADI ---

                    if (points.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: HistoryGraph(
                            dataPoints: points,
                            labels: labels,
                            title: "Dinamika (soniya)",
                            color: Colors.blue),
                      ),

                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 10)
                          ]),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                                color: Colors.grey[100],
                                borderRadius: BorderRadius.circular(15)),
                            child: Row(
                              children: [
                                _buildToggleBtn("TAYMER", true),
                                _buildToggleBtn("QO'LDA", false),
                              ],
                            ),
                          ),
                          const SizedBox(height: 25),
                          Row(
                            children: [
                              Expanded(child: _buildGenderDropdown()),
                              const SizedBox(width: 15),
                              Expanded(child: _buildAgeField()),
                            ],
                          ),
                          const SizedBox(height: 30),
                          AnimatedCrossFade(
                            firstChild: _buildTimerView(),
                            secondChild: _buildManualView(),
                            crossFadeState: _isTimerMode
                                ? CrossFadeState.showFirst
                                : CrossFadeState.showSecond,
                            duration: const Duration(milliseconds: 300),
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            height: 55,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _saveResult,
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: kTuruncuColor,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(15)),
                                  elevation: 5),
                              child: _isLoading
                                  ? const CircularProgressIndicator(
                                  color: Colors.white)
                                  : const Text("SAQLASH",
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16)),
                            ),
                          ),
                        ],
                      ),
                    ),

                    if (reversedDocs.isNotEmpty) ...[
                      const Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: 20, vertical: 10),
                          child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text("TARIX",
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey)))),
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: reversedDocs.length,
                        separatorBuilder: (c, i) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final data = reversedDocs[index];
                          final String rating = data['rating'] ?? "";
                          Color rateColor = Colors.grey;
                          if (rating.contains("A'LO")) {
                            rateColor = Colors.green;
                          } else if (rating.contains("YAXSHI")) {
                            rateColor = Colors.blue;
                          } else if (rating.contains("QONIQARLI")) {
                            rateColor = Colors.orange;
                          } else {
                            rateColor = Colors.red;
                          }

                          return Card(
                            color: Colors.white,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15)),
                            elevation: 2,
                            child: ListTile(
                              leading: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                      color: rateColor.withOpacity(0.1),
                                      shape: BoxShape.circle),
                                  child: Icon(Icons.timer, color: rateColor)),
                              title: Text(
                                  "${data['minutes']} daq ${data['seconds']} sek",
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                              subtitle: Text(data['formattedDate']),
                              trailing: IconButton(
                                  icon: const Icon(Icons.delete,
                                      color: Colors.redAccent),
                                  onPressed: () => _deleteRecord(data['id'])),
                            ),
                          );
                        },
                      ),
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

  Widget _buildToggleBtn(String text, bool isTimer) {
    bool isActive = _isTimerMode == isTimer;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _isTimerMode = isTimer),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
              color: isActive ? Colors.white : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              boxShadow: isActive
                  ? [
                BoxShadow(
                    color: Colors.black.withOpacity(0.05), blurRadius: 4)
              ]
                  : []),
          child: Text(text,
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isActive ? kTuruncuColor : Colors.grey)),
        ),
      ),
    );
  }

  Widget _buildTimerView() {
    bool isRunning = _stopwatch.isRunning;
    return Column(
      children: [
        Text(_formattedTime,
            style: TextStyle(
                fontSize: 70,
                fontWeight: FontWeight.w900,
                color: isRunning ? kTuruncuColor : Colors.black87,
                letterSpacing: 2,
                fontFeatures: const [FontFeature.tabularFigures()])),
        const SizedBox(height: 20),
        GestureDetector(
          onTap: _toggleTimer,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            height: 90,
            width: 90,
            decoration: BoxDecoration(
                color: isRunning ? Colors.white : kTuruncuColor,
                shape: BoxShape.circle,
                border: isRunning ? Border.all(color: Colors.red, width: 4) : null,
                boxShadow: [
                  BoxShadow(
                      color: (isRunning ? Colors.red : kTuruncuColor)
                          .withOpacity(0.4),
                      blurRadius: 20,
                      offset: const Offset(0, 5))
                ]),
            child: Icon(
                isRunning ? Icons.stop_rounded : Icons.play_arrow_rounded,
                color: isRunning ? Colors.red : Colors.white,
                size: 50),
          ),
        ),
      ],
    );
  }

  Widget _buildManualView() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildBigTimeInput(_minCtrl, "DAQIQA"),
        const Padding(
            padding: EdgeInsets.symmetric(horizontal: 10),
            child: Text(":",
                style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: kTuruncuColor,
                    height: 1))),
        _buildBigTimeInput(_secCtrl, "SONIYA"),
      ],
    );
  }

  Widget _buildGenderDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Jins", style: TextStyle(color: Colors.grey, fontSize: 12)),
        const SizedBox(height: 5),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
              color: Colors.grey[100], borderRadius: BorderRadius.circular(12)),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _gender,
              isExpanded: true,
              icon: const Icon(Icons.arrow_drop_down, color: kTuruncuColor),
              items: ["Erkak", "Ayol"]
                  .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                  .toList(),
              onChanged: (v) => setState(() => _gender = v!),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAgeField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Yosh", style: TextStyle(color: Colors.grey, fontSize: 12)),
        const SizedBox(height: 5),
        TextField(
          controller: _ageCtrl,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          decoration: InputDecoration(
              filled: true,
              fillColor: Colors.grey[100],
              contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none),
              hintText: "18"),
        ),
      ],
    );
  }

  Widget _buildBigTimeInput(TextEditingController ctrl, String label) {
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.grey.shade300, width: 2)),
          child: Center(
            child: TextField(
              controller: ctrl,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87),
              inputFormatters: [
                LengthLimitingTextInputFormatter(2),
                FilteringTextInputFormatter.digitsOnly
              ],
              decoration: const InputDecoration(
                  hintText: "00",
                  hintStyle: TextStyle(color: Colors.grey),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(label,
            style: const TextStyle(
                color: Colors.grey,
                fontSize: 10,
                fontWeight: FontWeight.bold)),
      ],
    );
  }
}