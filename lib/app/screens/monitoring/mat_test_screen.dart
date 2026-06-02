import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'dart:math' as math;
import '../../../config/constants.dart';
import '../../widgets/info_header.dart';
import '../../widgets/history_graph.dart';
import '../../../services/repository_service.dart';

class MatTestScreen extends StatefulWidget {
  const MatTestScreen({super.key});

  @override
  State<MatTestScreen> createState() => _MatTestScreenState();
}

class _MatTestScreenState extends State<MatTestScreen> {
  final RepositoryService _repo = RepositoryService();
  bool _isLoading = false;

  final List<TextEditingController> _minControllers = List.generate(3, (_) => TextEditingController());
  final List<TextEditingController> _secControllers = List.generate(3, (_) => TextEditingController());
  final List<TextEditingController> _bpmControllers = List.generate(3, (_) => TextEditingController());

  double? _calculatedXRaw;
  final double _fixedLimitBpm = 180.0;
  List<FlSpot> _graphSpots = [];

  double _chartMinX = 0;
  double _chartMaxX = 0;
  double _chartMinY = 0;
  double _chartMaxY = 195;

  final List<String> _defaultRests = ["1 min 20 sek", "1 min 40 sek", "- (Finish)"];
  List<Map<String, dynamic>> _history = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final data = await _repo.getMeasurements('mat_results');
    if (mounted) setState(() => _history = data);
  }

  String _formatSeconds(double seconds) {
    double absVal = seconds.abs();
    int m = absVal.toInt();
    int s = ((absVal - m) * 60).round();
    if (s == 60) {
      m += 1;
      s = 0;
    }
    return "$m:${s.toString().padLeft(2, '0')}";
  }

  void _calculateAndSave() async {
    FocusScope.of(context).unfocus();
    List<FlSpot> tempSpots = [];

    try {
      for (int i = 0; i < 3; i++) {
        String m = _minControllers[i].text;
        String s = _secControllers[i].text;
        String bpm = _bpmControllers[i].text;

        if (m.isEmpty || s.isEmpty || bpm.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Barcha kataklarni to'ldiring!")));
          return;
        }

        double totalMinutes = double.parse(m) + (double.parse(s) / 60);
        double heartRate = double.parse(bpm);
        tempSpots.add(FlSpot(-totalMinutes, heartRate));
      }

      tempSpots.sort((a, b) => a.x.compareTo(b.x));

      FlSpot p2 = tempSpots[1];
      FlSpot p3 = tempSpots[2];
      double intersectX;

      if ((p3.x - p2.x).abs() < 0.0001) {
        intersectX = p3.x;
      } else {
        double m = (p3.y - p2.y) / (p3.x - p2.x);
        intersectX = p3.x + (_fixedLimitBpm - p3.y) / m;
      }

      List<FlSpot> extendedSpots = List.from(tempSpots);
      extendedSpots.add(FlSpot(intersectX, _fixedLimitBpm));
      extendedSpots.sort((a, b) => a.x.compareTo(b.x));

      double minDataX = extendedSpots.first.x;
      double maxDataX = extendedSpots.last.x;
      double paddingX = 0.2;

      setState(() {
        _graphSpots = extendedSpots;
        _calculatedXRaw = intersectX;
        _chartMinX = minDataX - paddingX;
        _chartMaxX = maxDataX + paddingX;
        double minBpm = tempSpots.map((e)=>e.y).reduce(math.min);
        _chartMinY = minBpm - 10;
        _isLoading = true;
      });

      await _saveToLocal();

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Xatolik! Raqamlarni tekshiring.")));
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveToLocal() async {
    if (_calculatedXRaw == null) return;

    double realTimeMin = _calculatedXRaw!.abs();
    int min = realTimeMin.toInt();
    int sec = ((realTimeMin - min) * 60).round();

    await _repo.saveMeasurement('mat_results', {
      'threshold_time_raw': realTimeMin,
      'threshold_hr': _fixedLimitBpm,
      'formatted_time': "$min min $sec sek",
      'formattedDate': DateFormat('dd.MM.yyyy').format(DateTime.now()),
      'monthName': DateFormat('MMMM', 'uz').format(DateTime.now()),
    });

    await _loadHistory();
    setState(() => _isLoading = false);
    if(mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Saqlandi!"), backgroundColor: Colors.green));
    }
  }

  void _deleteRecord(String docId) async {
    bool confirm = await showDialog(context: context, builder: (ctx) => AlertDialog(title: const Text("O'chirish"), content: const Text("O'chirilsinmi?"), actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("YO'Q")), TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text("HA", style: TextStyle(color: Colors.red)))])) ?? false;
    if (confirm) {
      await _repo.deleteMeasurement('mat_results', docId);
      _loadHistory();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kTuruncuColor,
      appBar: AppBar(title: const Text("MAXSUS AMALIY TEST"), backgroundColor: Colors.transparent, elevation: 0, iconTheme: const IconThemeData(color: Colors.white), titleTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)),
      body: Column(
        children: [
          Expanded(
            child: Container(
              decoration: const BoxDecoration(color: Color(0xFFF5F5F5), borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 30),
                child: Column(
                  children: [
                    const InfoHeader(title: "MAT TESTI (ANAEROB OSTONA)", description: "Yurak urishi 180 yuch ga yetganda vaqt qancha bo'lishini aniqlash. Vaqt (daqiqa:soniya) kamayib borish tartibida kiritiladi.", icon: Icons.show_chart),
                    Container(
                      margin: const EdgeInsets.all(16), padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                      child: Column(children: [
                        _buildTableHeader(), const Divider(),
                        ...List.generate(3, (index) => _buildInputRow(index)),
                        const SizedBox(height: 20),
                        SizedBox(width: double.infinity, height: 55, child: ElevatedButton(onPressed: _isLoading ? null : _calculateAndSave, style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))), child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text("HISOBLASH VA SAQLASH", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16))))
                      ]),
                    ),
                    if (_calculatedXRaw != null) _buildCartesianGraph(),
                    _buildHistorySection(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCartesianGraph() {
    double realResult = _calculatedXRaw!.abs();
    int rMin = realResult.toInt();
    int rSec = ((realResult - rMin) * 60).round();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16), padding: const EdgeInsets.all(15), height: 400,
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.black12, width: 1), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
      child: Column(children: [
        const Text("180 YUCH OSTONA GRAFIGI", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        const SizedBox(height: 15),
        Expanded(child: Padding(padding: const EdgeInsets.only(right: 20, bottom: 10), child: LineChart(LineChartData(
          clipData: const FlClipData.all(), backgroundColor: Colors.white,
          gridData: const FlGridData(show: true, drawVerticalLine: true),
          titlesData: FlTitlesData(show: true, rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)), topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              bottomTitles: AxisTitles(axisNameWidget: const Text("Vaqt (daqiqa)", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)), sideTitles: SideTitles(showTitles: true, reservedSize: 30, interval: 1 / 6, getTitlesWidget: (value, meta) { return Padding(padding: const EdgeInsets.only(top: 5.0), child: Text(_formatSeconds(value), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold))); })),
              leftTitles: AxisTitles(axisNameWidget: const Text("YUCH", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)), sideTitles: SideTitles(showTitles: true, reservedSize: 40, interval: 20, getTitlesWidget: (value, meta) => Text(value.toInt().toString(), style: const TextStyle(fontSize: 10))))),
          borderData: FlBorderData(show: true, border: const Border(left: BorderSide(color: Colors.black, width: 2), bottom: BorderSide(color: Colors.black, width: 2))),
          minX: _chartMinX, maxX: _chartMaxX, minY: _chartMinY, maxY: _chartMaxY,
          lineBarsData: [
            LineChartBarData(spots: _graphSpots, isCurved: false, color: Colors.black.withOpacity(0.7), barWidth: 3, dotData: const FlDotData(show: true)),
            LineChartBarData(spots: [FlSpot(_chartMinX, _fixedLimitBpm), FlSpot(_chartMaxX, _fixedLimitBpm)], color: Colors.red, barWidth: 2, dashArray: [5, 5], dotData: const FlDotData(show: false)),
            LineChartBarData(spots: [FlSpot(_calculatedXRaw!, _fixedLimitBpm), FlSpot(_calculatedXRaw!, _chartMinY)], color: Colors.red, barWidth: 2, dashArray: [5, 5], dotData: const FlDotData(show: false)),
          ],
        )))),
        Container(padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15), decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), borderRadius: BorderRadius.circular(10)), child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [Text("180 yuch da: $rMin daq $rSec sek", style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 16))]))
      ]),
    );
  }

  Widget _buildHistorySection() {
    List<double> trendPoints = [];
    List<String> trendLabels = [];
    final reversedList = _history.reversed.toList();

    for (var data in reversedList) {
      if (data['threshold_time_raw'] != null) {
        trendPoints.add((data['threshold_time_raw'] as num).toDouble());
        trendLabels.add(data['monthName'] ?? "");
      }
    }

    return Column(children: [
      const SizedBox(height: 30),
      if(trendPoints.isNotEmpty) ...[
        const Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Align(alignment: Alignment.centerLeft, child: Text("OYLIK DINAMIKA", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)))),
        const SizedBox(height: 10),
        HistoryGraph(dataPoints: trendPoints, labels: trendLabels, title: "Vaqt o'zgarishi", color: Colors.blueAccent),
      ],
      const Padding(padding: EdgeInsets.fromLTRB(16, 20, 16, 10), child: Align(alignment: Alignment.centerLeft, child: Text("TARIX", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)))),
      ListView.separated(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), padding: const EdgeInsets.symmetric(horizontal: 16), itemCount: reversedList.length, separatorBuilder: (c,i) => const SizedBox(height: 10), itemBuilder: (context, index) {
        final data = reversedList[index];
        return Card(color: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), elevation: 2, child: ListTile(contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), leading: Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.purple.withOpacity(0.1), shape: BoxShape.circle), child: const Icon(Icons.calendar_month, color: Colors.purple)), title: Text(data['monthName'] ?? "", style: const TextStyle(fontWeight: FontWeight.w900, color: kTuruncuColor, fontSize: 16)), subtitle: Text("180 yuch da: ${data['formatted_time']}\n${data['formattedDate'] ?? ''}", style: const TextStyle(fontSize: 12)), trailing: IconButton(icon: const Icon(Icons.delete, color: Colors.redAccent), onPressed: () => _deleteRecord(data['id']))));
      }),
      const SizedBox(height: 30),
    ]);
  }

  Widget _buildTableHeader() {
    return const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Row(children: [SizedBox(width: 25, child: Text("№", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))), Expanded(flex: 2, child: Text("Vaqt (daq:sek)", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))), SizedBox(width: 5), Expanded(flex: 2, child: Text("YUCH", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))), SizedBox(width: 5), Expanded(flex: 2, child: Text("Dam olish", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)))]));
  }

  Widget _buildInputRow(int index) {
    Color rowColor = index == 0 ? Colors.green : (index == 1 ? Colors.orange : Colors.red);
    return Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Row(children: [SizedBox(width: 25, child: CircleAvatar(radius: 12, backgroundColor: rowColor.withOpacity(0.1), child: Text("${index + 1}", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: rowColor)))), Expanded(flex: 2, child: Row(children: [Expanded(child: _miniInput(_minControllers[index], "4")), const Text(" : ", style: TextStyle(fontWeight: FontWeight.bold)), Expanded(child: _miniInput(_secControllers[index], "00"))])), const SizedBox(width: 5), Expanded(flex: 2, child: _miniInput(_bpmControllers[index], "1${index+2}0")), const SizedBox(width: 5), Expanded(flex: 2, child: Text(_defaultRests[index], style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold), textAlign: TextAlign.center))]));
  }

  Widget _miniInput(TextEditingController ctrl, String hint) {
    return Container(height: 40, decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.grey.shade200)), child: TextField(controller: ctrl, keyboardType: TextInputType.number, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold), decoration: InputDecoration(hintText: hint, hintStyle: TextStyle(color: Colors.grey.shade300), border: InputBorder.none, contentPadding: const EdgeInsets.only(bottom: 8))));
  }
}