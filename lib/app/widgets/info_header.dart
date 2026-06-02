import 'dart:async';
import 'package:flutter/material.dart';
import '../../config/constants.dart';

class InfoHeader extends StatefulWidget {
  final String title;
  final String description; // Faqat izoh qoldi
  final IconData? icon;

  const InfoHeader({
    super.key,
    required this.title,
    required this.description,
    this.icon,
  });

  @override
  State<InfoHeader> createState() => _InfoHeaderState();
}

class _InfoHeaderState extends State<InfoHeader> {
  bool _isExpanded = true;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Sahifa ochilganda 5 soniyadan keyin avtomatik yopiladi
    _startAutoCollapseTimer();
  }

  void _startAutoCollapseTimer() {
    _timer = Timer(const Duration(seconds: 60), () {
      if (mounted) {
        setState(() {
          _isExpanded = false;
        });
      }
    });
  }

  void _toggle() {
    if (_timer != null) {
      _timer!.cancel();
    }
    setState(() {
      _isExpanded = !_isExpanded;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _toggle,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: _isExpanded
              ? Border.all(color: kTuruncuColor.withOpacity(0.3), width: 1.5)
              : Border.all(color: Colors.transparent),
          boxShadow: [
            BoxShadow(
              color: kTuruncuColor.withOpacity(0.15),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          children: [
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: widget.icon != null
                  ? Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: kTuruncuColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(widget.icon, color: kTuruncuColor),
              )
                  : null,
              title: Text(
                widget.title.toUpperCase(),
                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
              ),
              subtitle: Row(
                children: [
                  Text(
                    _isExpanded ? "Yopish uchun bosing" : "Ma'lumot olish",
                    style: TextStyle(
                        color: _isExpanded ? Colors.grey : kTuruncuColor,
                        fontWeight: _isExpanded ? FontWeight.normal : FontWeight.bold,
                        fontSize: 12
                    ),
                  ),
                  if (!_isExpanded)
                    const Icon(Icons.touch_app, size: 14, color: kTuruncuColor)
                ],
              ),
              trailing: AnimatedRotation(
                turns: _isExpanded ? 0.5 : 0.0,
                duration: const Duration(milliseconds: 300),
                child: const Icon(Icons.keyboard_arrow_down, color: kTuruncuColor, size: 30),
              ),
            ),
            AnimatedCrossFade(
              firstChild: const SizedBox.shrink(),
              secondChild: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Divider(),
                    const SizedBox(height: 10),
                    // Faqat bitta IZOH bo'limi qoldi
                    _buildSection("IZOH", widget.description),
                  ],
                ),
              ),
              crossFadeState: _isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
              duration: const Duration(milliseconds: 300),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.info_outline, size: 16, color: kTuruncuColor),
            const SizedBox(width: 8),
            Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.bold, color: kTuruncuColor, fontSize: 14)
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
            content,
            style: const TextStyle(color: Colors.black87, height: 1.5, fontSize: 15)
        ),
      ],
    );
  }
}