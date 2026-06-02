import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// --- API KEYS ---
// Remote Config orqali olinadi, bu fallback
const String kGeminiApiKey = "";

// --- COLORS ---
const Color kTuruncuColor = Color(0xFFFF5E00); // Asosiy olovrang
const Color kTuruncuAccent = Color(0xFFFF9100);
const Color kTextBlack = Color(0xFF1A1A1A);
const Color kDarkBackground = Color(0xFF121212); // Faqat Splash uchun
const Color kCardColor = Colors.white;

const Color kOrangeDark = kTuruncuColor;
const Color kOrangeLight = kTuruncuAccent;

const double kBorderRadius = 20.0;

const LinearGradient kMainBackgroundGradient = LinearGradient(
  colors: [kTuruncuColor, kTuruncuColor],
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
);

const LinearGradient kButtonGradient = LinearGradient(
  colors: [kTuruncuColor, Color(0xFFE65100)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

// --- TEXT STYLES ---
TextStyle kHeadStyle = GoogleFonts.bebasNeue(
  fontSize: 36,
  color: Colors.white,
  letterSpacing: 1.5,
);

TextStyle kCardTitleStyle = GoogleFonts.poppins(
  color: kTextBlack,
  fontSize: 16,
  fontWeight: FontWeight.w900,
  height: 1.1,
);

TextStyle kCardSubtitleStyle = GoogleFonts.poppins(
  color: Colors.grey,
  fontSize: 12,
  fontWeight: FontWeight.w600,
);

TextStyle kNeonHeaderStyle = GoogleFonts.poppins(
  color: Colors.white,
  fontSize: 18,
  fontWeight: FontWeight.w900,
);