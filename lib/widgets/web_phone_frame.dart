import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../config/constants.dart';

class WebPhoneFrame extends StatefulWidget {
  final Widget child;

  const WebPhoneFrame({super.key, required this.child});

  @override
  State<WebPhoneFrame> createState() => _WebPhoneFrameState();
}

class _WebPhoneFrameState extends State<WebPhoneFrame> {
  // Boshlang'ich holat - mobil ko'rinish
  bool _isMobileView = true;

  @override
  Widget build(BuildContext context) {
    // Agar Web bo'lmasa, o'zgarishsiz qaytaradi (Androidga ta'sir qilmaydi)
    if (!kIsWeb) return widget.child;

    return Scaffold(
      backgroundColor: Colors.grey[200], // Orqa fon
      body: Stack(
        children: [
          // 1. ASOSIY KONTENT (Ramka ichida yoki to'liq ekran)
          Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              width: _isMobileView ? 400 : MediaQuery.of(context).size.width,
              height: _isMobileView ? MediaQuery.of(context).size.height - 40 : MediaQuery.of(context).size.height,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: _isMobileView ? BorderRadius.circular(30) : BorderRadius.zero,
                boxShadow: _isMobileView
                    ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  )
                ]
                    : [],
                border: _isMobileView ? Border.all(color: Colors.black, width: 8) : null,
              ),
              child: ClipRRect(
                borderRadius: _isMobileView ? BorderRadius.circular(22) : BorderRadius.zero,
                child: widget.child,
              ),
            ),
          ),

          // 2. BOSHQARUV TUGMALARI (O'ng burchakda)
          Positioned(
            top: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10),
                ],
              ),
              child: Row(
                children: [
                  Tooltip(
                    message: "Mobil ko'rinish",
                    child: IconButton(
                      // --- O'ZGARISH: Aktiv bo'lmagan ikonka rangini qoraroq qildik ---
                      icon: Icon(Icons.phone_android, color: _isMobileView ? kTuruncuColor : Colors.black54),
                      onPressed: () => setState(() => _isMobileView = true),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Tooltip(
                    message: "To'liq ekran",
                    child: IconButton(
                      // --- O'ZGARISH: Aktiv bo'lmagan ikonka rangini qoraroq qildik ---
                      icon: Icon(Icons.fullscreen, color: !_isMobileView ? kTuruncuColor : Colors.black54),
                      onPressed: () => setState(() => _isMobileView = false),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}