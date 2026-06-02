import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../config/constants.dart';
import '../../../data/fatigue_data.dart';
import '../../widgets/history_graph.dart';
import '../../../services/repository_service.dart';

class FatigueTestScreen extends StatefulWidget {
  const FatigueTestScreen({super.key});

  @override
  State<FatigueTestScreen> createState() => _FatigueTestScreenState();
}

class _FatigueTestScreenState extends State<FatigueTestScreen> {
  final RepositoryService _repo = RepositoryService();
  bool _isLoading = false;
  int _currentIndex = 0;
  int _currentScore = 0;
  bool _showResult = false;
  Map<String, dynamic>? _resultData;
  List<Map<String, dynamic>> _history = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final data = await _repo.getMeasurements('fatigue_results');
    if (mounted) setState(() => _history = data);
  }

  void _answerQuestion(int score) {
    setState(() {
      _currentScore += score;
      if (_currentIndex < FatigueData.questions.length - 1) {
        _currentIndex++;
      } else {
        _calculateResult();
      }
    });
  }

  void _calculateResult() async {
    setState(() => _isLoading = true);
    final evaluation = FatigueData.getResult(_currentScore);

    await _repo.saveMeasurement('fatigue_results', {
      'score': _currentScore,
      'title': evaluation['title'],
      'formattedDate': DateFormat('dd.MM').format(DateTime.now()),
    });

    await _loadHistory();

    setState(() {
      _isLoading = false;
      _showResult = true;
      _resultData = evaluation;
      _resultData!['total_score'] = _currentScore;
    });
  }

  void _deleteRecord(String docId) async {
    bool confirm = await showDialog(context: context, builder: (ctx) => AlertDialog(title: const Text("O'chirish"), content: const Text("O'chirilsinmi?"), actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("YO'Q")), TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text("HA", style: TextStyle(color: Colors.red)))])) ?? false;
    if (confirm) {
      await _repo.deleteMeasurement('fatigue_results', docId);
      _loadHistory();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_showResult) return _buildResultScreen();

    return Scaffold(
      backgroundColor: kTuruncuColor,
      appBar: AppBar(title: const Text("Charchoq testi"), backgroundColor: Colors.transparent, elevation: 0, iconTheme: const IconThemeData(color: Colors.white), titleTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)),
      body: Column(
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(color: Color(0xFFF5F5F5), borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
              child: _isLoading ? const Center(child: CircularProgressIndicator(color: kTuruncuColor)) : SingleChildScrollView(
                child: Column(
                  children: [
                    Padding(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20), child: LinearProgressIndicator(value: (_currentIndex + 1) / FatigueData.questions.length, backgroundColor: Colors.grey[300], color: kTuruncuColor, minHeight: 8, borderRadius: BorderRadius.circular(4))),
                    Text("Savol ${_currentIndex + 1} / ${FatigueData.questions.length}", style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.bold)),
                    Container(
                      margin: const EdgeInsets.all(16), padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)]),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(FatigueData.questions[_currentIndex]['question'], style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 20),
                        ...List.generate((FatigueData.questions[_currentIndex]['answers'] as List).length, (index) {
                          final answer = FatigueData.questions[_currentIndex]['answers'][index];
                          return Padding(padding: const EdgeInsets.only(bottom: 10), child: ElevatedButton(onPressed: () => _answerQuestion(answer['score']), style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black, elevation: 2, padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15), side: BorderSide(color: Colors.grey.shade300)), alignment: Alignment.centerLeft), child: Row(children: [CircleAvatar(radius: 12, backgroundColor: kTuruncuColor.withOpacity(0.1), child: Text("${index + 1}", style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: kTuruncuColor))), const SizedBox(width: 10), Expanded(child: Text(answer['text'], style: const TextStyle(fontSize: 16)))])));
                        })
                      ]),
                    ),
                    const SizedBox(height: 20),
                    _buildHistoryList(),
                    const SizedBox(height: 50),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryList() {
    final points = _history.map((d) => (d['score'] as int).toDouble()).toList();
    final labels = _history.map((d) => d['formattedDate'] as String).toList();
    final reversedDocs = _history.reversed.toList();

    return Column(
      children: [
        if (points.isNotEmpty) Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), child: HistoryGraph(dataPoints: points, labels: labels, title: "Toliqish darajasi tarixi", color: Colors.blueGrey)),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Align(alignment: Alignment.centerLeft, child: Text("TARIX", style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.bold)))),
        ListView.builder(
          shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), padding: const EdgeInsets.all(16), itemCount: reversedDocs.length,
          itemBuilder: (context, index) {
            final data = reversedDocs[index];
            return Card(color: Colors.white, margin: const EdgeInsets.only(bottom: 10), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), child: ListTile(leading: CircleAvatar(backgroundColor: Colors.blueGrey.withOpacity(0.1), child: Text("${data['score']}", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blueGrey))), title: Text(data['title'] ?? "", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis), subtitle: Text(data['formattedDate']), trailing: IconButton(icon: const Icon(Icons.delete, color: Colors.redAccent), onPressed: () => _deleteRecord(data['id']))));
          },
        ),
      ],
    );
  }

  Widget _buildResultScreen() {
    final color = Color(_resultData!['color']);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text("TEST NATIJASI"), backgroundColor: color, centerTitle: true, leading: IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)), foregroundColor: Colors.white),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          Container(padding: const EdgeInsets.all(30), decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle), child: Text("${_resultData!['total_score']}", style: TextStyle(fontSize: 60, fontWeight: FontWeight.w900, color: color))),
          const SizedBox(height: 10), Text("JAMI BALL", style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.bold)), const SizedBox(height: 30),
          Text(_resultData!['title'], textAlign: TextAlign.center, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)), const SizedBox(height: 20),
          _buildResultCard("HOLAT TAVSIFI", _resultData!['description'], Icons.info, Colors.blue),
          _buildResultCard("FIZIOLOGIK JARAYON", _resultData!['physiology'], Icons.medical_services, Colors.purple),
          _buildResultCard("ILMIY XULOSA", _resultData!['conclusion'], Icons.science, Colors.orange),
          _buildResultCard("TAVSIYA", _resultData!['recommendation'], Icons.recommend, Colors.green),
          const SizedBox(height: 30), SizedBox(width: double.infinity, height: 55, child: ElevatedButton(onPressed: () => Navigator.pop(context), style: ElevatedButton.styleFrom(backgroundColor: color, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))), child: const Text("TUSHUNARLI", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))))
        ]),
      ),
    );
  }

  Widget _buildResultCard(String title, String content, IconData icon, Color iconColor) {
    return Card(margin: const EdgeInsets.only(bottom: 15), elevation: 3, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: [Icon(icon, color: iconColor), const SizedBox(width: 10), Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: iconColor))]), const Divider(), Text(content, style: const TextStyle(fontSize: 16, height: 1.5))])));
  }
}