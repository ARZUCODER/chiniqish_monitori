import 'package:flutter/material.dart';
import '../../config/constants.dart';

class PremiumCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String imagePath;
  final String btnText;
  final VoidCallback onTap;
  final IconData? icon;

  const PremiumCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.imagePath,
    required this.onTap,
    this.btnText = "DAVOM ETISH", // Tarjima faylidan keladi aslida
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    bool isNetworkImage = imagePath.startsWith('http');

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 160,
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: Colors.white, // Karta rangi top-toza OQ
          borderRadius: BorderRadius.circular(kBorderRadius),
          boxShadow: [
            // 1-qavat soya: Yumshoq va keng tarqalgan
            BoxShadow(
              color: Colors.grey.withOpacity(0.15),
              blurRadius: 20,
              offset: const Offset(0, 10),
              spreadRadius: 2,
            ),
            // 2-qavat soya: Aniqroq va pastda (3D effekt uchun)
            BoxShadow(
              color: kTuruncuColor.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(kBorderRadius),
          child: Stack(
            children: [
              // Orqa fondagi bezaklar (Doiralar)
              Positioned(
                right: -30, top: -30,
                child: CircleAvatar(
                  radius: 80,
                  backgroundColor: kTuruncuColor.withOpacity(0.08), // Sal yorqinroq
                ),
              ),
              Positioned(
                left: -20, bottom: -40,
                child: CircleAvatar(
                  radius: 60,
                  backgroundColor: kTuruncuColor.withOpacity(0.05), // Kulrang o'rniga olovrang tus
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Expanded(
                      flex: 6,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            children: [
                              if (icon != null)
                                Container(
                                  padding: const EdgeInsets.all(8), // Kattaroq padding
                                  margin: const EdgeInsets.only(right: 8),
                                  decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(10),
                                      boxShadow: [ // Ikonka orqasiga ham kichik soya
                                        BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)
                                      ]
                                  ),
                                  child: Icon(icon, color: kTuruncuColor, size: 20),
                                ),
                              Expanded(
                                child: Text(
                                  title.toUpperCase(),
                                  style: kCardTitleStyle.copyWith(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.black87, // Qora rang aniqroq
                                  ),
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          // Subtitle rangini ochroq qilamiz, title ajralib turishi uchun
                          Text(
                            subtitle,
                            style: kCardSubtitleStyle.copyWith(
                                color: Colors.grey.shade600,
                                fontWeight: FontWeight.w500
                            ),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const Spacer(),
                          // Tugma dizayni
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                            decoration: BoxDecoration(
                              gradient: kButtonGradient, // Gradient ishlatamiz
                              borderRadius: BorderRadius.circular(25), // Dumaloqroq
                              boxShadow: [
                                BoxShadow(
                                  color: kTuruncuColor.withOpacity(0.4),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                )
                              ],
                            ),
                            child: Text(
                              btnText.toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 4,
                      child: isNetworkImage
                          ? Image.network(
                        imagePath,
                        fit: BoxFit.contain,
                        errorBuilder: (c,e,s) => Icon(Icons.broken_image, color: Colors.grey[300], size: 50),
                      )
                          : Image.asset(
                        imagePath,
                        fit: BoxFit.contain,
                        errorBuilder: (c,e,s) => Icon(Icons.fitness_center, color: Colors.grey[300], size: 50),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}