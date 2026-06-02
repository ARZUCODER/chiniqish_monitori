class FatigueData {
  static const List<Map<String, dynamic>> questions = [
    {
      'id': 1,
      'question': 'Tungi uyqu sifati?',
      'answers': [
        {'text': 'Tez uxlayman, tinch', 'score': 0},
        {'text': 'Ko‘p u yoq-bu yoqqa ag‘darilaman', 'score': 1},
        {'text': 'Ko‘zim yumuq, lekin miyam uxlamaydi', 'score': 2},
      ]
    },
    {
      'id': 2,
      'question': 'Ishtahangiz qanaqa?',
      'answers': [
        {'text': 'Juda yaxshi', 'score': 0},
        {'text': 'Faqat kuch bilan yeyman (majburiy)', 'score': 1},
        {'text': 'Ovqat ko‘rsam ko‘nglim ayniydi', 'score': 2},
      ]
    },
    {
      'id': 3,
      'question': 'Uyqudan oldin gadjetlar?',
      'answers': [
        {'text': '15 daqiqadan kam', 'score': 0},
        {'text': '1-2 soat o‘tirib qolaman', 'score': 1},
        {'text': 'Uxlagim kelsa ham telefondan chiqolmayman', 'score': 2},
      ]
    },
    {
      'id': 4,
      'question': 'Ertalabki puls (tinch holatda)?',
      'answers': [
        {'text': 'Doimgidek (normada)', 'score': 0},
        {'text': 'Odatdagidan 2-4 taga ko‘p', 'score': 1},
        {'text': 'Odatdagidan 5-8 ta yoki undan ko‘p', 'score': 2},
      ]
    },
    {
      'id': 5,
      'question': 'Mashg‘ulotga bo‘lgan ishtiyoq?',
      'answers': [
        {'text': 'Zalga yugurib boraman', 'score': 0},
        {'text': 'Kerakligi uchun boraman', 'score': 1},
        {'text': 'O‘ylasam ham charchayman', 'score': 2},
      ]
    },
    {
      'id': 6,
      'question': 'Tanadagi og‘riqlar?',
      'answers': [
        {'text': 'Hech qayer og‘rimaydi', 'score': 0},
        {'text': 'Yengil charchoq og‘rig‘i bor', 'score': 1},
        {'text': 'Bo‘g‘im va mushaklarda keskin og‘riq', 'score': 2},
      ]
    },
    {
      'id': 7,
      'question': 'Nafas olish holati?',
      'answers': [
        {'text': 'Erkin va yengil', 'score': 0},
        {'text': 'Nafas olishda biroz og‘irlik', 'score': 1},
        {'text': 'Tinch turganda ham havo yetmaydi', 'score': 2},
      ]
    },
    {
      'id': 8,
      'question': 'Qo‘shimcha jismoniy yuklama?',
      'answers': [
        {'text': 'Faqat asosiy sport', 'score': 0},
        {'text': 'Yengil uy ishlari', 'score': 1},
        {'text': 'Og‘ir jismoniy mehnat/ish', 'score': 2},
      ]
    },
    {
      'id': 9,
      'question': 'Ratsion va ovqatlanish?',
      'answers': [
        {'text': 'Ha, hammasi yetarli', 'score': 0},
        {'text': 'Qisman yetarli', 'score': 1},
        {'text': 'Ko‘p narsa yegim keladi, imkon yo‘q', 'score': 2},
      ]
    },
    {
      'id': 10,
      'question': 'Diqqatni jamlash?',
      'answers': [
        {'text': 'Juda yaxshi', 'score': 0},
        {'text': 'Biroz parishonxotirman', 'score': 1},
        {'text': 'Diqqatimni umuman yig‘olmayman', 'score': 2},
      ]
    },
    {
      'id': 11,
      'question': 'Kayfiyat va asab tizimi?',
      'answers': [
        {'text': 'Doim ijobiy', 'score': 0},
        {'text': 'Tez achchig‘im chiqadi', 'score': 1},
        {'text': 'Hech narsa yoqmaydi, tushkunlik', 'score': 2},
      ]
    },
    {
      'id': 12,
      'question': 'Terlash darajasi?',
      'answers': [
        {'text': 'Odatdagidek', 'score': 0},
        {'text': 'Mashg‘ulotda juda tez terlayman', 'score': 1},
        {'text': 'Hatto oddiy harakatda sovuq ter', 'score': 2},
      ]
    },
    {
      'id': 13,
      'question': 'Ovqat hazm qilish?',
      'answers': [
        {'text': 'Juda yaxshi', 'score': 0},
        {'text': 'Qorin dam bo‘lishi yoki og‘riq', 'score': 1},
        {'text': 'Ich ketishi yoki qabziyat', 'score': 2},
      ]
    },
    {
      'id': 14,
      'question': 'Uyqu davomiyligi?',
      'answers': [
        {'text': '8 soatdan ko‘p', 'score': 0},
        {'text': '6-7 soat', 'score': 1},
        {'text': '5 soatdan kam', 'score': 2},
      ]
    },
    {
      'id': 15,
      'question': 'Natijaga ishonch?',
      'answers': [
        {'text': 'Rekordlarni yangilayman', 'score': 0},
        {'text': 'Natijam to‘xtab qolgandek', 'score': 1},
        {'text': 'Natijam pasayib boryapti', 'score': 2},
      ]
    },
    {
      'id': 16,
      'question': 'Mushaklardagi achishish (Laktat)?',
      'answers': [
        {'text': 'Faqat og‘ir yuklamada', 'score': 0},
        {'text': 'Tez "tortishib" qolyapti', 'score': 1},
        {'text': 'Oddiy yurishda ham achishish bor', 'score': 2},
      ]
    },
  ];

  static Map<String, dynamic> getResult(int score) {
    if (score <= 8) {
      return {
        'title': 'Kompensatsiya va Yuqori Adaptatsiya',
        'color': 0xFF4CAF50,
        'description': 'Bu holatda organizmning energiya resurslari (glikogen va ATF) to‘liq tiklangan.',
        'physiology': 'Markaziy asab tizimida qo‘zg‘alish va tormozlanish jarayonlari muvozanatda. Vegetativ ko‘rsatkichlar (puls va nafas) bazal darajada.',
        'conclusion': 'Organizm "Superkompensatsiya" bosqichida. Mashg‘ulotlarning hajmi va intensivligini oshirish natijadorlikning maksimal o‘sishiga olib keladi. Anaerob va aerob potensial yuqori.',
        'recommendation': 'Mashg‘ulotlarni reja asosida davom ettiring va yangi rekordlarga intiling.'
      };
    } else if (score <= 17) {
      return {
        'title': 'Funksional Kumulyativ Toliqish',
        'color': 0xFFFFC107,
        'description': 'Bu bosqichda organizmning tiklanish tizimi yuklamadan biroz ortda qolishni boshlaydi.',
        'physiology': 'Simpatik asab tizimining ustunligi kuzatiladi. Ertalabki bradikardiyaning susayishi (puls ortishi) yurakning zo‘riqish bilan ishlayotganini ko‘rsatadi.',
        'conclusion': 'Organizmda "Negativ adaptatsiya" xavfi bor. Glikogen zaxiralari kamaygan.',
        'recommendation': '"Yuklamani yengillashtirish" (Tapering) haftasini o‘tkazish. Anaerob mashqlarni kamaytirib, aerob tiklanish mashqlariga o‘tish zarur.'
      };
    } else if (score <= 25) {
      return {
        'title': 'Dekompensatsiya va Biokimyoviy Atsidoz',
        'color': 0xFFFF9800,
        'description': 'Bu bosqichda mushak va qon tizimida metabolik chiqindilar (laktat, vodorod ionlari, kreatinin) me’yoridan ortib ketgan.',
        'physiology': '"Metabolik atsidoz". Mushak hujayralaridagi mitoxondriyalar laktatni energiyaga aylantirishga ulgurmayapti. MATning koordinatsion funksiyasi susaygan.',
        'conclusion': 'Organizm "Energetik defitsit" holatida. Ushbu bosqichda mashq qilish mushak tolalarining mikro-travmalariga va gormonal tizimning (kortizol ortishi, testosteron tushishi) izdan chiqishiga olib keladi.',
        'recommendation': 'Zudlik bilan farmakologik va fizioterapevtik tiklanish (massaj, limfodrenaj, antioksidantlar) talab etiladi.'
      };
    } else {
      return {
        'title': 'Patologik o‘ta toliqish — Peretrenirovannost',
        'color': 0xFFF44336,
        'description': 'Bu sport tibbiyotida kasallik holati deb baholanadi.',
        'physiology': 'Vegetativ asab tizimining chuqur depressiyasi. Yurak ritmining buzilishi va miokardning qayta tiklanish qobiliyati pasayishi. Immun tizimi "falaj" holatida.',
        'conclusion': 'Organizmning "Adaptiv imkoniyatlari tanazzuli". Bu bosqichda jismoniy yuklama nafaqat foyda bermaydi, balki yurak yetishmovchiligi yoki surunkali jarohatlarga sabab bo‘ladi.',
        'recommendation': 'To‘liq klinik dam olish (1–3 hafta). Спорт диетологи ва шифокори назоратида реабилитация.'
      };
    }
  }
}