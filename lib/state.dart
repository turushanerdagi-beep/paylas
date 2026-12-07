import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import 'bayram_data.dart';

const mor = Color(0xFF713DC7);
const lacivert = Color(0xFF1E2A44);
const lavanta = Color(0xFFF0E9FC);
const krem = Color(0xFFF7F3EC);
const mercan = Color(0xFFE87583);
const turkuaz = Color(0xFF1F7377);
const bordo = Color(0xFFA3293B);

/// Türkçe büyük harf: i -> İ, ı -> I.
String trUpper(String s) =>
    s.replaceAll('i', 'İ').replaceAll('ı', 'I').toUpperCase();

class TextLayer {
  String text;
  double size;
  Color color;
  int role; // 0 üst etiket, 1 başlık, 2 açıklama
  bool imza = false; // kullanıcının imza satırı

  TextLayer(this.text, {this.size = 30, this.color = Colors.white, this.role = 2});

  TextLayer copy() =>
      TextLayer(text, size: size, color: color, role: role)..imza = imza;

  Map<String, dynamic> toJson() => {
        't': text,
        's': size,
        'c': color.toARGB32(),
        'r': role,
        if (imza) 'i': true,
      };

  static TextLayer fromJson(Map<String, dynamic> j) => TextLayer(
        j['t'] as String,
        size: (j['s'] as num).toDouble(),
        color: Color(j['c'] as int),
        role: j['r'] as int,
      )..imza = j['i'] as bool? ?? false;
}

/// Hazır görünüm: yazı tipleri, yerleşim, perde ve süsler tek dokunuşla değişir.
class Look {
  final String name;
  final String titleFont;
  final String bodyFont;
  final TextAlign align;
  final double y; // -1 üst, 0 orta, 1 alt
  final String scrim; // bottom, top, full, light, none
  final double dim;
  final bool frame;
  final bool rule;
  final bool upper;
  final bool band;
  final double titleScale;
  final Color text;
  final Color accent;

  const Look(
    this.name,
    this.titleFont,
    this.bodyFont, {
    this.align = TextAlign.left,
    this.y = 0.86,
    this.scrim = 'bottom',
    this.dim = 0.6,
    this.frame = false,
    this.rule = false,
    this.upper = false,
    this.band = false,
    this.titleScale = 1.0,
    this.text = Colors.white,
    this.accent = const Color(0xFFFFD166),
  });
}

const looks = <Look>[
  Look('Klasik', 'Playfair Display', 'Montserrat', rule: true),
  Look('Modern', 'Montserrat', 'Montserrat', align: TextAlign.center, y: 0, scrim: 'full', dim: 0.4),
  Look('Zarif', 'Cormorant Garamond', 'Raleway', align: TextAlign.center, y: -0.72, scrim: 'top', frame: true, titleScale: 1.15),
  Look('El yazısı', 'Dancing Script', 'Poppins', align: TextAlign.center, y: 0.05, scrim: 'full', dim: 0.28, titleScale: 1.3),
  Look('Afiş', 'Bebas Neue', 'Oswald', upper: true, titleScale: 1.45, rule: true),
  Look('Kurumsal', 'Oswald', 'Raleway', y: -0.84, scrim: 'top', upper: true, rule: true),
  Look('Açık', 'Abril Fatface', 'Poppins', align: TextAlign.center, y: 0, scrim: 'light', dim: 0.6, text: lacivert, accent: mor, frame: true),
  Look('Samimi', 'Pacifico', 'Poppins', align: TextAlign.center, y: 0.8, titleScale: 1.1),
  Look('Not', 'Caveat', 'Caveat', y: 0, scrim: 'full', dim: 0.3, titleScale: 1.35),
  Look('Şeritli', 'Montserrat', 'Montserrat', scrim: 'none', dim: 0, band: true),
];

const titleFonts = <String>[
  'Playfair Display', 'Montserrat', 'Cormorant Garamond', 'Dancing Script', 'Bebas Neue',
  'Oswald', 'Abril Fatface', 'Pacifico', 'Caveat', 'Lora', 'Poppins', 'Raleway',
];

const arts = <String, String>{
  'Düz': 'plain',
  'Gün doğumu': 'sunrise',
  'Deniz': 'waves',
  'Gece': 'night',
  'Konfeti': 'confetti',
  'Geometrik': 'geo',
  'Bayrak': 'flag',
  'Halkalar': 'rings',
  'Kurumsal': 'blocks',
  'Işın': 'burst',
};

const gradients = <List<Color>>[
  [Color(0xFF7B3FD1), Color(0xFF1E2A44)],
  [Color(0xFFF27A8A), Color(0xFFF7B267)],
  [Color(0xFF1F7377), Color(0xFF12343B)],
  [Color(0xFF7FC4E8), Color(0xFF1F5FA8)],
  [Color(0xFFE30A17), Color(0xFF9B0711)],
  [Color(0xFF1E2A44), Color(0xFF0E1526)],
  [Color(0xFFF9C46B), Color(0xFFE8623D)],
  [Color(0xFF2F6B3F), Color(0xFF14301F)],
  [Color(0xFF3A3A3A), Color(0xFF0D0D0D)],
  [Color(0xFFF7F3EC), Color(0xFFE2D3BD)],
];

/// Hazır arka fon fotoğrafları (assets/arka/<dosya>.jpg).
const _temelFonlar = <String, String>{
  'Deniz gün doğumu': 'gundogumu_deniz',
  'Çay ve simit': 'cay_simit',
  'Zeytin ve deniz': 'zeytin_gundogumu',
  'Gün batımı': 'gun_batimi',
  'Turkuaz kıyı': 'turkuaz_kiyi',
  'Begonvilli sokak': 'begonvil_sokak',
  'Cami': 'cami',
  'Yıldızlı gece': 'yildizli_gece',
  'Datça koyu': 'datca_koy',
  'Zeytinlik yolu': 'zeytin_yolu',
  'Islak sokak': 'islak_sokak',
  'Badem çiçeği': 'badem',
  'Karanfil ve mum': 'karanfil_mum',
  'Havai fişek': 'havai_fisek',
  'Türk kahvesi': 'kahve',
  'Çiçek buketi': 'buket',
  'Taş ev': 'tas_ev',
  'Alışveriş': 'alisveris',
  'Yeşil desen': 'yesil_desen',
  'Fenerli avlu': 'avlu',
  'Balonlar': 'balon',
  'Öğretmen masası': 'ogretmen',
  'El ele': 'kagit_figur',
  'Bayrak': 'bayrak',
  'Bayrak 2': 'bayrak2',
  'Bayrak gün batımı': 'bayrak_gunbatimi',
  'Anma': 'anma',
  'Cam bina': 'cam_bina',
  'Yelkenli': 'yelkenli',
  'Sisli vadi': 'sisli_vadi',
  'Ay ışığı': 'ay_isigi',
  'Sonbahar': 'sonbahar',
  'Karlı Kapadokya': 'gece_001',
  'Turkuaz koy': 'gece_002',
  'Pamukkale': 'gece_003',
  'Doğum günü': 'gece_004',
  'Kutlama': 'gece_005',
  'Düğün masası': 'gece_006',
  'Yeni doğan': 'gece_007',
  'Mezuniyet': 'gece_008',
  'Anneler Günü': 'gece_009',
  'Babalar Günü': 'gece_010',
  'Öğretmenler Günü': 'gece_011',
  'Başsağlığı': 'gece_012',
  'Anma 2': 'gece_013',
  'Türk bayrağı': 'gece_014',
  'Anıtkabir': 'gece_015',
  '29 Ekim gecesi': 'gece_016',
  'Meclis salonu': 'gece_017',
  'Çocuk parkı': 'gece_018',
  'Yeni yol': 'gece_019',
  'Fidan dikimi': 'gece_020',
  'Yeşil yaprak': 'gece_021',
  'Türk kahvaltısı': 'gece_022',
  'Dolunay': 'gece_023',
  'Kamp ateşi': 'gece_024',
  'Gül ve tesbih': 'gece_025',
  'Bulutların üstü': 'gece_026',
  'Kitap ve kahve': 'gece_027',
  'Sonbahar ormanı': 'gece_028',
  'Cuma sabahı': 'gece_029',
  'Cami avlusu': 'gece_030',
  'Ramazan gecesi': 'gece_031',
  'Bayram sabahı': 'gece_032',
  'Bayram sofrası': 'gece_033',
  'Kandil gecesi': 'gece_034',
  'Karlı kulübe': 'gece_035',
  'Yılbaşı': 'gece_036',
  'Lale bahçesi': 'gece_037',
  'Mavi koy': 'gece_038',
  'Zeytin hasadı': 'gece_039',
  'Karadeniz yaylası': 'gece_040',
  'Pamukkale gün batımı': 'gece_041',
  'Doğum günü pastası': 'gece_042',
  'Şampanya': 'gece_043',
  'Düğün akşamı': 'gece_044',
  'Bebek': 'gece_045',
  'Mezuniyet töreni': 'gece_046',
  'Şakayık': 'gece_047',
  'Baba hediyesi': 'gece_048',
  'Sınıf': 'gece_049',
  'Yeni park': 'gece_050',
  'Asfalt çalışması': 'gece_051',
  'Fidan': 'gece_052',
  'Su damlası': 'gece_053',
  'Ay ışığında deniz': 'gece_054',
  'Zeytinlik': 'gece_055',
  'Pembe buket': 'gece_056',
  'Hediye kutusu': 'gece_057',
  'Okul sırası': 'gece_058',
  'Yeşil yaprak 2': 'gece_059',
  'Yıldızlı kamp': 'gece_062',
  'Kahvaltı sofrası': 'gece_066',
};

/// Tüm hazır fonlar: temel fonlar + bayram/kandil fonları.
final backgrounds = <String, String>{
  ..._temelFonlar,
  for (final b in bayramlar)
    for (var i = 0; i < b.fonlar.length; i++) '${b.ad} ${i + 1}': b.fonlar[i],
};

const formats = <String, double>{
  'Hikâye': 9 / 16,
  'Gönderi': 4 / 5,
  'Kare': 1.0,
};

const tracks = <String, String>{
  'Sakin': 'sakin',
  'Umutlu': 'umutlu',
  'Duygusal': 'duygusal',
  'Neşeli': 'neseli',
  'Sinematik': 'sinematik',
  'Huzur': 'huzur',
};

class Design {
  String name;
  String category;
  Color bgA;
  Color bgB;
  List<TextLayer> layers;

  String? photo;
  String? asset; // backgrounds içindeki dosya adı
  String art = 'plain';
  int seed = 1;
  String titleFont = 'Playfair Display';
  String bodyFont = 'Montserrat';
  TextAlign align = TextAlign.left;
  double posY = 0.86;
  String scrim = 'bottom';
  double dim = 0.6;
  bool frame = false;
  bool rule = false;
  bool upper = false;
  bool band = false;
  double titleScale = 1.0;
  Color accent = const Color(0xFFFFD166);
  double ratio = 9 / 16;
  String? music; // tracks içindeki dosya adı
  int seconds = 15;

  Design(this.name, this.category, this.bgA, this.bgB, this.layers);

  void applyLook(Look l) {
    titleFont = l.titleFont;
    bodyFont = l.bodyFont;
    align = l.align;
    posY = l.y;
    scrim = l.scrim;
    dim = l.dim;
    frame = l.frame;
    rule = l.rule;
    upper = l.upper;
    band = l.band;
    titleScale = l.titleScale;
    accent = l.accent;
    for (final t in layers) {
      t.color = l.band ? Colors.white : l.text;
    }
  }

  Design copy() {
    final d = Design(
        name, category, bgA, bgB, layers.map((l) => l.copy()).toList());
    d.photo = photo;
    d.asset = asset;
    d.art = art;
    d.seed = seed;
    d.titleFont = titleFont;
    d.bodyFont = bodyFont;
    d.align = align;
    d.posY = posY;
    d.scrim = scrim;
    d.dim = dim;
    d.frame = frame;
    d.rule = rule;
    d.upper = upper;
    d.band = band;
    d.titleScale = titleScale;
    d.accent = accent;
    d.ratio = ratio;
    d.music = music;
    d.seconds = seconds;
    return d;
  }
}

Map<String, dynamic> designToJson(Design d) => {
      'name': d.name,
      'category': d.category,
      'bgA': d.bgA.toARGB32(),
      'bgB': d.bgB.toARGB32(),
      'layers': d.layers.map((l) => l.toJson()).toList(),
      'photo': d.photo,
      'asset': d.asset,
      'art': d.art,
      'seed': d.seed,
      'titleFont': d.titleFont,
      'bodyFont': d.bodyFont,
      'align': d.align.index,
      'posY': d.posY,
      'scrim': d.scrim,
      'dim': d.dim,
      'frame': d.frame,
      'rule': d.rule,
      'upper': d.upper,
      'band': d.band,
      'titleScale': d.titleScale,
      'accent': d.accent.toARGB32(),
      'ratio': d.ratio,
      'music': d.music,
      'seconds': d.seconds,
    };

Design designFromJson(Map<String, dynamic> j) {
  final d = Design(
    j['name'] as String,
    j['category'] as String,
    Color(j['bgA'] as int),
    Color(j['bgB'] as int),
    (j['layers'] as List)
        .map((e) => TextLayer.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList(),
  );
  d.photo = j['photo'] as String?;
  d.asset = j['asset'] as String?;
  d.art = j['art'] as String;
  d.seed = j['seed'] as int;
  d.titleFont = j['titleFont'] as String;
  d.bodyFont = j['bodyFont'] as String;
  d.align = TextAlign.values[j['align'] as int];
  d.posY = (j['posY'] as num).toDouble();
  d.scrim = j['scrim'] as String;
  d.dim = (j['dim'] as num).toDouble();
  d.frame = j['frame'] as bool;
  d.rule = j['rule'] as bool;
  d.upper = j['upper'] as bool;
  d.band = j['band'] as bool;
  d.titleScale = (j['titleScale'] as num).toDouble();
  d.accent = Color(j['accent'] as int);
  d.ratio = (j['ratio'] as num).toDouble();
  d.music = j['music'] as String?;
  d.seconds = j['seconds'] as int;
  return d;
}

Design blankDesign() {
  final d = Design('Yeni tasarım', 'Özel', gradients[0][0], gradients[0][1],
      [TextLayer('Metninizi yazın', size: 34, role: 1)]);
  d.applyLook(looks[1]);
  d.art = 'rings';
  return d;
}

int _seed = 0;

Design _t(String name, String cat, String kicker, String title, String body,
    int grad, int look, String art, {String? asset, double? y}) {
  final d = Design(name, cat, gradients[grad][0], gradients[grad][1], [
    if (kicker.isNotEmpty) TextLayer(kicker, size: 11, role: 0),
    TextLayer(title, size: 32, role: 1),
    if (body.isNotEmpty) TextLayer(body, size: 15, role: 2),
  ]);
  d.applyLook(looks[look]);
  d.art = art;
  d.asset = asset;
  if (y != null) d.posY = y;
  d.seed = ++_seed;
  return d;
}

const _temelKategoriler = <String>[
  'Günaydın',
  'Deniz ve tatil',
  'Özel günler',
  'Millî günler',
  'Cuma ve dinî günler',
  'Kişisel',
  'Kamu ve siyaset',
  'Ticari',
];

final templateCategories = <String>[
  ..._temelKategoriler,
  for (final b in bayramlar)
    if (b.gorsel > 0) b.ad,
];

final List<Design> _temelSablonlar = [
  _t('Günaydın', 'Günaydın', '', 'Günaydın', 'Yeni bir gün, yeni bir umut.', 6, 0, 'sunrise', asset: 'gundogumu_deniz'),
  _t('Hayırlı sabahlar', 'Günaydın', '', 'Hayırlı sabahlar', 'Gününüz bereketli olsun.', 1, 3, 'sunrise', asset: 'cay_simit', y: -0.5),
  _t('Kahve keyfi', 'Günaydın', 'Günaydın', 'Kahveler benden', 'Güzel bir gün olsun.', 6, 3, 'sunrise', asset: 'kahve', y: -0.55),
  _t('Zeytinlik sabahı', 'Günaydın', '', 'Günaydın', 'Bugün güzel şeyler olacak.', 6, 2, 'sunrise', asset: 'zeytin_yolu', y: -0.75),
  _t('İyi haftalar', 'Günaydın', 'Pazartesi', 'İyi haftalar', 'Güzel bir hafta olsun.', 3, 1, 'rings', asset: 'sisli_vadi', y: -0.05),
  _t('Mutlu pazarlar', 'Günaydın', '', 'Mutlu pazarlar', 'Keyifli bir gün dileğiyle.', 6, 7, 'sunrise', asset: 'zeytin_gundogumu', y: 0.55),
  _t('Çay keyfi', 'Günaydın', 'Günaydın', 'Çaylar benden', 'Güzel bir gün olsun.', 6, 0, 'sunrise', asset: 'cay_simit', y: -0.6),
  _t('Bahar geldi', 'Günaydın', '', 'Bahar geldi', 'Her şey yeniden başlıyor.', 1, 6, 'plain', asset: 'badem', y: 0.5),
  _t('Denizin sesi', 'Deniz ve tatil', '', 'Denizin sesi', 'Dalgalar anlatsın.', 3, 3, 'waves', asset: 'turkuaz_kiyi', y: -0.05),
  _t("Datça'dan selamlar", 'Deniz ve tatil', 'Tatil', "Datça'dan selamlar", '', 3, 4, 'waves', asset: 'datca_koy', y: 0.86),
  _t('Tatil modu', 'Deniz ve tatil', '', 'Tatil modu', 'Güneş, deniz, huzur.', 1, 7, 'waves', asset: 'begonvil_sokak', y: 0.8),
  _t('Ege sokakları', 'Deniz ve tatil', 'Tatil', 'Ege sokakları', 'Begonviller açmış.', 1, 9, 'waves', asset: 'begonvil_sokak', y: 0.7),
  _t('Sabah denizi', 'Deniz ve tatil', '', 'Deniz kenarında', 'Huzurun adresi.', 3, 0, 'waves', asset: 'zeytin_gundogumu', y: 0.6),
  _t('Gün batımı', 'Deniz ve tatil', '', 'Gün batımı', 'Günün en güzel saati.', 6, 2, 'sunrise', asset: 'gun_batimi', y: -0.72),
  _t('Yelkenli', 'Deniz ve tatil', '', 'Rüzgâr nereye, biz oraya', '', 6, 3, 'sunrise', asset: 'yelkenli', y: -0.35),
  _t('Mavi koy', 'Deniz ve tatil', 'Tatil', 'Mavinin en güzel hâli', '', 3, 1, 'waves', asset: 'turkuaz_kiyi', y: 0.0),
  _t('Dünya Engelliler Günü', 'Özel günler', '3 Aralık', 'Dünya Engelliler Günü',
      'Engelsiz bir yaşam, hepimizin ortak sorumluluğu.', 0, 5, 'rings', asset: 'kagit_figur', y: -0.6),
  _t('Öğretmenler Günü', 'Özel günler', '24 Kasım', 'Öğretmenler Günü', 'Kutlu olsun.', 2, 2, 'rings', asset: 'ogretmen', y: -0.7),
  _t('Anneler Günü', 'Özel günler', '', 'Anneler Günü kutlu olsun', 'İyi ki varsın.', 1, 6, 'confetti', asset: 'buket', y: -0.6),
  _t('Yeni yıl', 'Özel günler', 'Yeni yıl', 'Mutlu yıllar', 'Sağlık ve huzur getirsin.', 5, 1, 'night', asset: 'havai_fisek', y: -0.05),
  _t('Merhaba sonbahar', 'Özel günler', '', 'Merhaba sonbahar', 'Yapraklar düşerken.', 6, 0, 'plain', asset: 'sonbahar', y: 0.86),
  _t('Cumhuriyet Bayramı', 'Millî günler', '29 Ekim', 'Cumhuriyet Bayramı', 'Kutlu olsun.', 4, 4, 'flag', asset: 'bayrak2', y: 0.82),
  _t('Zafer Bayramı', 'Millî günler', '30 Ağustos', 'Zafer Bayramı', 'Kutlu olsun.', 4, 0, 'flag', asset: 'bayrak', y: 0.82),
  _t('23 Nisan', 'Millî günler', '23 Nisan', 'Ulusal Egemenlik ve Çocuk Bayramı', 'Kutlu olsun.', 4, 0, 'flag', asset: 'bayrak2', y: 0.84),
  _t('19 Mayıs', 'Millî günler', '19 Mayıs', "Atatürk'ü Anma, Gençlik ve Spor Bayramı", 'Kutlu olsun.', 4, 5, 'flag', asset: 'bayrak_gunbatimi', y: -0.84),
  _t('10 Kasım', 'Millî günler', '10 Kasım', 'Saygı ve özlemle anıyoruz', '', 8, 2, 'plain', asset: 'anma', y: -0.7),
  _t('Çizim bayrak', 'Millî günler', '', 'Bayramımız kutlu olsun', '', 4, 1, 'flag', y: 0.3),
  _t('Cuma mesajı', 'Cuma ve dinî günler', '', 'Hayırlı Cumalar', 'Dualarınız kabul olsun.', 2, 2, 'geo', asset: 'cami', y: -0.6),
  _t('Bayram kutlaması', 'Cuma ve dinî günler', '', 'Bayramınız mübarek olsun', '', 7, 3, 'geo', asset: 'yesil_desen', y: -0.05),
  _t('Camili bayram', 'Cuma ve dinî günler', '', 'Hayırlı bayramlar', 'Nice bayramlara.', 7, 2, 'geo', asset: 'cami', y: -0.55),
  _t('Kandil mesajı', 'Cuma ve dinî günler', '', 'Kandiliniz mübarek olsun', '', 5, 2, 'night', asset: 'avlu', y: -0.72),
  _t('Cuma avlu', 'Cuma ve dinî günler', '', 'Cumanız mübarek olsun', '', 2, 3, 'geo', asset: 'avlu', y: -0.6),
  _t('Doğum günü', 'Kişisel', 'Doğum günü', 'İyi ki doğdun', '[İSİM]', 0, 6, 'confetti', asset: 'balon', y: -0.1),
  _t('İyi geceler', 'Kişisel', '', 'İyi geceler', 'Huzurlu uykular.', 5, 3, 'night', asset: 'yildizli_gece', y: -0.15),
  _t('Ay ışığı', 'Kişisel', '', 'Tatlı rüyalar', 'Yarın yeni bir gün.', 5, 2, 'night', asset: 'ay_isigi', y: -0.2),
  _t('İyi akşamlar', 'Kişisel', '', 'İyi akşamlar', 'Huzurlu bir akşam olsun.', 5, 0, 'night', asset: 'islak_sokak', y: -0.7),
  _t('Aile anısı', 'Kişisel', '', 'Ailem', 'En güzel anılar.', 6, 8, 'plain', asset: 'zeytin_yolu', y: -0.6),
  _t('Ziyaret paylaşımı', 'Kamu ve siyaset', 'Ziyaret', '[ZİYARET EDİLEN YER]', '[TARİH]', 5, 5, 'blocks', asset: 'cam_bina', y: -0.8),
  _t('Açılış daveti', 'Kamu ve siyaset', 'Davet', 'Açılışımıza davetlisiniz', '[TARİH VE YER]', 0, 0, 'blocks'),
  _t('Başsağlığı', 'Kamu ve siyaset', '', 'Başsağlığı', '[MESAJINIZ]', 8, 2, 'plain', asset: 'karanfil_mum', y: -0.6),
  _t('Hizmet bilgilendirmesi', 'Kamu ve siyaset', 'Bilgilendirme', 'Çalışmalarımız sürüyor', '[KONU VE YER]', 2, 9, 'blocks'),
  _t('Bayrak mesajı', 'Kamu ve siyaset', '', '[MESAJINIZ]', '[ADINIZ VE GÖREVİNİZ]', 4, 0, 'flag', asset: 'bayrak', y: 0.82),
  _t('Kampanya duyurusu', 'Ticari', 'Hafta sonuna özel', '%[ORAN] indirim', '[ÜRÜN VEYA MAĞAZA]', 1, 1, 'burst', asset: 'alisveris', y: -0.5),
  _t('Emlak ilanı', 'Ticari', 'Satılık', '3+1 daire', '[FİYAT VE TELEFON]', 5, 9, 'blocks', asset: 'tas_ev', y: -0.75),
  _t('Yeni ürün', 'Ticari', 'Yeni', '[ÜRÜN ADI]', 'Şimdi mağazamızda.', 0, 1, 'burst'),
  _t('Karlı Kapadokya', 'Günaydın', 'Günaydın', 'Kapadokya\'dan günaydın', '', 6, 0, 'plain', asset: 'gece_001', y: 0.62),
  _t('Turkuaz koy', 'Deniz ve tatil', 'Tatil', 'Mavi yolculuk', 'Huzur burada.', 6, 1, 'plain', asset: 'gece_002', y: 0.62),
  _t('Pamukkale', 'Deniz ve tatil', '', 'Pamukkale', 'Bembeyaz bir masal.', 6, 2, 'plain', asset: 'gece_003', y: 0.62),
  _t('Doğum günü', 'Kişisel', '', 'İyi ki doğdun', 'Nice mutlu yıllara.', 6, 3, 'plain', asset: 'gece_004', y: 0.62),
  _t('Kutlama', 'Kişisel', 'Tebrikler', 'Başarının şerefine', '', 6, 2, 'plain', asset: 'gece_005', y: 0.62),
  _t('Düğün masası', 'Kişisel', 'Davetlisiniz', 'Düğünümüze bekleriz', '', 6, 2, 'plain', asset: 'gece_006', y: 0.62),
  _t('Yeni doğan', 'Kişisel', 'Hoş geldin', 'Ailemizin yeni üyesi', 'Hayırlı olsun.', 6, 7, 'plain', asset: 'gece_007', y: 0.62),
  _t('Mezuniyet', 'Kişisel', '', 'Mezun olduk', 'Emeklerin karşılığı.', 6, 1, 'plain', asset: 'gece_008', y: 0.62),
  _t('Anneler Günü', 'Özel günler', '', 'Anneler Günün kutlu olsun', 'Canım annem.', 6, 3, 'plain', asset: 'gece_009', y: 0.62),
  _t('Babalar Günü', 'Özel günler', '', 'Babalar Günün kutlu olsun', 'Canım babam.', 6, 0, 'plain', asset: 'gece_010', y: 0.62),
  _t('Öğretmenler Günü', 'Özel günler', '24 Kasım', 'Öğretmenler Günü', 'Emeğiniz için teşekkürler.', 6, 7, 'plain', asset: 'gece_011', y: 0.62),
  _t('Başsağlığı', 'Özel günler', '', 'Başımız sağ olsun', 'Mekânı cennet olsun.', 6, 2, 'plain', asset: 'gece_012', y: 0.62),
  _t('Anma', 'Millî günler', '', 'Saygıyla anıyoruz', '', 6, 2, 'plain', asset: 'gece_013', y: 0.62),
  _t('Türk bayrağı', 'Millî günler', '', 'Ay yıldızın gölgesinde', '', 6, 4, 'plain', asset: 'gece_014', y: 0.62),
  _t('Anıtkabir', 'Millî günler', '10 Kasım', 'Saygı ve özlemle', '', 6, 5, 'plain', asset: 'gece_015', y: 0.62),
  _t('29 Ekim gecesi', 'Millî günler', '29 Ekim', 'Cumhuriyet Bayramı kutlu olsun', '', 6, 4, 'plain', asset: 'gece_016', y: 0.62),
  _t('Meclis salonu', 'Kamu ve siyaset', 'Duyuru', 'Meclis toplantısı', 'Tüm halkımız davetlidir.', 6, 5, 'plain', asset: 'gece_017', y: 0.62),
  _t('Çocuk parkı', 'Kamu ve siyaset', 'Açılış', 'Yeni parkımız hizmette', '', 6, 1, 'plain', asset: 'gece_018', y: 0.62),
  _t('Yeni yol', 'Kamu ve siyaset', 'Çalışma', 'Yollarımız yenileniyor', '', 6, 5, 'plain', asset: 'gece_019', y: 0.62),
  _t('Fidan dikimi', 'Kamu ve siyaset', '', 'Geleceğe bir fidan', '', 6, 1, 'plain', asset: 'gece_020', y: 0.62),
  _t('Yeşil yaprak', 'Özel günler', '5 Haziran', 'Dünya Çevre Günü', '', 6, 1, 'plain', asset: 'gece_021', y: 0.62),
  _t('Türk kahvaltısı', 'Günaydın', '', 'Kahvaltı hazır', 'Afiyet olsun.', 6, 3, 'plain', asset: 'gece_022', y: 0.62),
  _t('Dolunay', 'Günaydın', '', 'İyi geceler', 'Huzurlu bir uyku dileğiyle.', 6, 2, 'plain', asset: 'gece_023', y: 0.62),
  _t('Kamp ateşi', 'Günaydın', '', 'İyi geceler', 'Yıldızlar sizinle olsun.', 6, 3, 'plain', asset: 'gece_024', y: 0.62),
  _t('Gül ve tesbih', 'Cuma ve dinî günler', '', 'Hayırlı cumalar', '', 6, 2, 'plain', asset: 'gece_025', y: 0.62),
  _t('Bulutların üstü', 'Günaydın', '', 'Zirveye devam', 'Her gün bir adım.', 6, 4, 'plain', asset: 'gece_026', y: 0.62),
  _t('Kitap ve kahve', 'Günaydın', '', 'Yağmurlu bir gün', 'Kitap ve kahve zamanı.', 6, 3, 'plain', asset: 'gece_027', y: 0.62),
  _t('Sonbahar ormanı', 'Günaydın', '', 'Merhaba sonbahar', '', 6, 2, 'plain', asset: 'gece_028', y: 0.62),
  _t('Cuma sabahı', 'Cuma ve dinî günler', '', 'Hayırlı cumalar', '', 6, 2, 'plain', asset: 'gece_029', y: 0.62),
  _t('Cami avlusu', 'Cuma ve dinî günler', '', 'Hayırlı akşamlar', '', 6, 2, 'plain', asset: 'gece_030', y: 0.62),
  _t('Ramazan gecesi', 'Cuma ve dinî günler', '', 'Hoş geldin Ramazan', '', 6, 2, 'plain', asset: 'gece_031', y: 0.62),
  _t('Bayram sabahı', 'Cuma ve dinî günler', '', 'Bayramınız mübarek olsun', '', 6, 2, 'plain', asset: 'gece_032', y: 0.62),
  _t('Bayram sofrası', 'Cuma ve dinî günler', '', 'Bayramınız kutlu olsun', '', 6, 3, 'plain', asset: 'gece_033', y: 0.62),
  _t('Kandil gecesi', 'Cuma ve dinî günler', '', 'Kandiliniz mübarek olsun', '', 6, 2, 'plain', asset: 'gece_034', y: 0.62),
  _t('Karlı kulübe', 'Günaydın', '', 'Kış geldi', 'Sıcacık bir gün dilerim.', 6, 3, 'plain', asset: 'gece_035', y: 0.62),
  _t('Yılbaşı', 'Özel günler', '', 'Mutlu yıllar', 'Yeni yılınız kutlu olsun.', 6, 4, 'plain', asset: 'gece_036', y: 0.62),
  _t('Lale bahçesi', 'Günaydın', '', 'Bahar geldi', '', 6, 3, 'plain', asset: 'gece_037', y: 0.62),
  _t('Mavi koy', 'Deniz ve tatil', '', 'Tatil başladı', '', 6, 1, 'plain', asset: 'gece_038', y: 0.62),
  _t('Zeytin hasadı', 'Günaydın', 'Ege', 'Hasat zamanı', 'Bereketli olsun.', 6, 0, 'plain', asset: 'gece_039', y: 0.62),
  _t('Karadeniz yaylası', 'Deniz ve tatil', 'Yayla', 'Yaylalardan selam', '', 6, 1, 'plain', asset: 'gece_040', y: 0.62),
  _t('Pamukkale gün batımı', 'Deniz ve tatil', '', 'Gün batımı', '', 6, 2, 'plain', asset: 'gece_041', y: 0.62),
  _t('Doğum günü pastası', 'Kişisel', '', 'Mutlu yıllar', 'Nice güzel yaşlara.', 6, 3, 'plain', asset: 'gece_042', y: 0.62),
  _t('Şampanya', 'Kişisel', '', 'Şerefe', '', 6, 2, 'plain', asset: 'gece_043', y: 0.62),
  _t('Düğün akşamı', 'Kişisel', 'Söz', 'Mutluluğa ilk adım', '', 6, 2, 'plain', asset: 'gece_044', y: 0.62),
  _t('Bebek', 'Kişisel', '', 'Hoş geldin bebek', '', 6, 7, 'plain', asset: 'gece_045', y: 0.62),
  _t('Mezuniyet töreni', 'Kişisel', 'Tebrikler', 'Mezuniyetin kutlu olsun', '', 6, 1, 'plain', asset: 'gece_046', y: 0.62),
  _t('Şakayık', 'Özel günler', '', 'İyi ki varsın anne', '', 6, 3, 'plain', asset: 'gece_047', y: 0.62),
  _t('Baba hediyesi', 'Özel günler', '', 'İyi ki varsın baba', '', 6, 0, 'plain', asset: 'gece_048', y: 0.62),
  _t('Sınıf', 'Özel günler', '', 'Öğretmenim', 'Teşekkürler.', 6, 7, 'plain', asset: 'gece_049', y: 0.62),
  _t('Yeni park', 'Kamu ve siyaset', '', 'Parkımız açıldı', 'Bekliyoruz.', 6, 1, 'plain', asset: 'gece_050', y: 0.62),
  _t('Asfalt çalışması', 'Kamu ve siyaset', 'Bilgilendirme', 'Yol çalışması', 'Anlayışınız için teşekkürler.', 6, 5, 'plain', asset: 'gece_051', y: 0.62),
  _t('Fidan', 'Kamu ve siyaset', '', 'Fidanlar toprakla buluştu', '', 6, 1, 'plain', asset: 'gece_052', y: 0.62),
  _t('Su damlası', 'Özel günler', '', 'Doğayı koru', '', 6, 1, 'plain', asset: 'gece_053', y: 0.62),
  _t('Ay ışığında deniz', 'Günaydın', '', 'İyi geceler', '', 6, 2, 'plain', asset: 'gece_054', y: 0.62),
  _t('Zeytinlik', 'Günaydın', '', 'Zeytin zamanı', '', 6, 0, 'plain', asset: 'gece_055', y: 0.62),
  _t('Pembe buket', 'Kişisel', '', 'Sana bir çiçek', '', 6, 3, 'plain', asset: 'gece_056', y: 0.62),
  _t('Hediye kutusu', 'Kişisel', '', 'Küçük bir hediye', '', 6, 0, 'plain', asset: 'gece_057', y: 0.62),
  _t('Okul sırası', 'Özel günler', '', 'Okullar açıldı', 'Başarılar dileriz.', 6, 7, 'plain', asset: 'gece_058', y: 0.62),
  _t('Yeşil yaprak 2', 'Günaydın', '', 'Yeşil bir gün', '', 6, 1, 'plain', asset: 'gece_059', y: 0.62),
  _t('Yıldızlı kamp', 'Günaydın', '', 'Yıldızlı bir gece', '', 6, 2, 'plain', asset: 'gece_062', y: 0.62),
  _t('Kahvaltı sofrası', 'Günaydın', '', 'Pazar kahvaltısı', '', 6, 3, 'plain', asset: 'gece_066', y: 0.62),
];

const _bayramGorunum = [2, 0, 3, 1, 5, 2, 0, 3, 1, 5];

/// Bir bayram için hazır tasarımlar: her fon fotoğrafına bir mesaj.
List<Design> bayramTasarimlari(Bayram b, {String? kicker}) => [
      for (var i = 0; i < b.fonlar.length; i++)
        _t('${b.ad} ${i + 1}', b.ad, kicker ?? b.kisa,
            b.mesajlar[i % b.mesajlar.length], '', 6,
            _bayramGorunum[i % _bayramGorunum.length], 'plain',
            asset: b.fonlar[i], y: 0.62),
    ];

final List<Design> allTemplates = [
  ..._temelSablonlar,
  for (final b in bayramlar) ...bayramTasarimlari(b),
];

class Brand {
  final String name;
  final String tone;
  final List<Color> colors;
  const Brand(this.name, this.tone, this.colors);
}

const brands = <Brand>[
  Brand('Kişisel hesabım', 'Kişisel · samimi dil', [turkuaz, mercan, krem]),
  Brand('Mühendislik şirketim', 'Kurumsal · resmî dil', [lacivert, bordo, Colors.white]),
  Brand('Mobil uygulamam', 'Ürün · sade dil', [mor, lavanta, lacivert]),
  Brand('Kurumsal faaliyetlerim', 'Kamu · bilgilendirici dil',
      [Color(0xFF2E6FB7), lacivert, Colors.white]),
];

class AppState extends ChangeNotifier {
  bool dark = false;
  double scale = 1.0;
  int brand = 0;
  final List<Design> designs = [];

  // İmza bilgileri (isteğe bağlı): paylaşıma tek dokunuşla eklenir.
  String imzaAd = '';
  String imzaUnvan = '';
  String imzaInstagram = '';

  bool get imzaVar =>
      imzaAd.trim().isNotEmpty ||
      imzaUnvan.trim().isNotEmpty ||
      imzaInstagram.trim().isNotEmpty;

  /// Paylaşıma eklenecek imza yazısı (boş satırlar atlanır).
  String get imzaYazisi {
    var ig = imzaInstagram.trim();
    if (ig.isNotEmpty && !ig.startsWith('@')) ig = '@$ig';
    return [imzaAd.trim(), imzaUnvan.trim(), ig]
        .where((e) => e.isNotEmpty)
        .join('\n');
  }

  Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/paylas_kayit.json');
  }

  /// Kayıtlı tasarımları ve ayarları telefondan okur.
  Future<void> load() async {
    try {
      final f = await _file();
      if (!await f.exists()) return;
      final j = jsonDecode(await f.readAsString()) as Map<String, dynamic>;
      dark = j['dark'] as bool? ?? false;
      scale = (j['scale'] as num?)?.toDouble() ?? 1.0;
      imzaAd = j['imzaAd'] as String? ?? '';
      imzaUnvan = j['imzaUnvan'] as String? ?? '';
      imzaInstagram = j['imzaInstagram'] as String? ?? '';
      designs
        ..clear()
        ..addAll((j['designs'] as List? ?? []).map(
            (e) => designFromJson(Map<String, dynamic>.from(e as Map))));
    } catch (_) {
      // Bozuk kayıt uygulamanın açılmasını engellemesin.
    }
  }

  Future<void> save() async {
    try {
      final f = await _file();
      await f.writeAsString(jsonEncode({
        'dark': dark,
        'scale': scale,
        'imzaAd': imzaAd,
        'imzaUnvan': imzaUnvan,
        'imzaInstagram': imzaInstagram,
        'designs': designs.map(designToJson).toList(),
      }));
    } catch (_) {}
  }

  void update(VoidCallback change) {
    change();
    notifyListeners();
    save();
  }
}

final app = AppState();

class SpecialDay {
  final DateTime date;
  final String name;
  const SpecialDay(this.date, this.name);
}

const _fixedDays = <List<Object>>[
  [1, 1, 'Yılbaşı'],
  [3, 18, 'Çanakkale Zaferi ve Şehitleri Anma Günü'],
  [4, 23, 'Ulusal Egemenlik ve Çocuk Bayramı'],
  [5, 1, 'Emek ve Dayanışma Günü'],
  [5, 19, "Atatürk'ü Anma, Gençlik ve Spor Bayramı"],
  [7, 15, 'Demokrasi ve Millî Birlik Günü'],
  [8, 30, 'Zafer Bayramı'],
  [10, 29, 'Cumhuriyet Bayramı'],
  [11, 10, "Atatürk'ü Anma Günü"],
  [11, 24, 'Öğretmenler Günü'],
  [12, 3, 'Dünya Engelliler Günü'],
  [12, 31, 'Yılbaşı gecesi'],
];

const aylar = <String>[
  'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
  'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık'
];

/// Bugünden itibaren sıradaki sabit tarihli özel günler.
List<SpecialDay> upcomingDays({int count = 4}) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final all = <SpecialDay>[];
  for (final year in [today.year, today.year + 1]) {
    for (final d in _fixedDays) {
      final date = DateTime(year, d[0] as int, d[1] as int);
      if (!date.isBefore(today)) all.add(SpecialDay(date, d[2] as String));
    }
  }
  for (final d in diniGunler) {
    final date = DateTime(d[0] as int, d[1] as int, d[2] as int);
    if (!date.isBefore(today)) all.add(SpecialDay(date, d[3] as String));
  }
  all.sort((a, b) => a.date.compareTo(b.date));
  return all.take(count).toList();
}

String dayLabel(DateTime d) => '${d.day} ${aylar[d.month - 1]}';

/// Bir özel gün için hazır öneriler: önce o güne ait şablonlar, sonra uygun fon ve mesajlarla yeni tasarımlar.
const _gunOnerileri = <String, List<List<String>>>{
  'Ramazan başlangıcı': [
    ['gece_031', 'gece_030', 'gece_034', 'cami'],
    ['Hoş geldin on bir ayın sultanı', 'Ramazan-ı Şerifiniz mübarek olsun', 'Hayırlı Ramazanlar', 'Rahmet ve bereket ayı başladı'],
  ],
  'Yılbaşı': [
    ['gece_036', 'gece_005', 'gece_043', 'havai_fisek'],
    ['Mutlu yıllar', 'Yeni yılınız kutlu olsun', 'Sağlık, huzur ve mutluluk dolu bir yıl', 'Yeni umutlara merhaba'],
  ],
  'Yılbaşı gecesi': [
    ['gece_036', 'gece_043', 'gece_005', 'havai_fisek'],
    ['Hoş geldin yeni yıl', 'Mutlu yıllar', 'Yeni yılda her şey gönlünüzce olsun', 'Nice güzel yıllara'],
  ],
  'Çanakkale Zaferi ve Şehitleri Anma Günü': [
    ['gece_014', 'gece_013', 'gece_012', 'bayrak2'],
    ['Çanakkale geçilmez', 'Şehitlerimizi rahmetle anıyoruz', 'Minnetle, saygıyla', '18 Mart ruhu'],
  ],
  'Ulusal Egemenlik ve Çocuk Bayramı': [
    ['gece_014', 'gece_018', 'gece_050', 'balon'],
    ['23 Nisan kutlu olsun', 'Egemenlik kayıtsız şartsız milletindir', 'Bayram çocukların', 'Geleceğimiz çocuklarımız'],
  ],
  'Emek ve Dayanışma Günü': [
    ['gece_026', 'gece_019', 'gece_014', 'gece_051'],
    ['1 Mayıs kutlu olsun', 'Alın terine selam', 'Emeğe saygı', 'Birlikte daha güçlüyüz'],
  ],
  "Atatürk'ü Anma, Gençlik ve Spor Bayramı": [
    ['gece_014', 'gece_015', 'gece_026', 'bayrak'],
    ['19 Mayıs kutlu olsun', 'Gençliğe hitabe', 'Bir milletin uyanışı', 'Ey Türk gençliği'],
  ],
  'Demokrasi ve Millî Birlik Günü': [
    ['gece_014', 'gece_013', 'gece_016', 'bayrak2'],
    ['15 Temmuz şehitlerimizi anıyoruz', 'Millî birlik, millî irade', 'Unutmadık, unutmayacağız', 'Demokrasi ve Millî Birlik Günü'],
  ],
  'Zafer Bayramı': [
    ['gece_014', 'gece_015', 'gece_016', 'bayrak_gunbatimi'],
    ['30 Ağustos Zafer Bayramı kutlu olsun', 'Büyük zaferin yıl dönümü', 'Ordular, ilk hedefiniz Akdeniz', 'Zafer bizim'],
  ],
  'Cumhuriyet Bayramı': [
    ['gece_016', 'gece_014', 'gece_015', 'havai_fisek'],
    ['Cumhuriyet Bayramımız kutlu olsun', 'Nice yüz yıllara', 'Cumhuriyet fazilettir', '29 Ekim'],
  ],
  "Atatürk'ü Anma Günü": [
    ['gece_015', 'gece_013', 'gece_012', 'anma'],
    ['Saygı ve özlemle anıyoruz', 'Yolundayız', '10 Kasım 09.05', 'Minnetle anıyoruz'],
  ],
  'Öğretmenler Günü': [
    ['gece_011', 'gece_049', 'gece_058', 'ogretmen'],
    ['Öğretmenler Günü kutlu olsun', 'Emeğiniz için teşekkürler', 'Işığınız yolumuzu aydınlatsın', 'Canım öğretmenim'],
  ],
  'Dünya Engelliler Günü': [
    ['gece_026', 'gece_020', 'gece_037', 'gece_053', 'gece_028', 'gece_040'],
    ['Engelleri birlikte aşalım', 'Sevgi engel tanımaz', 'Farklılıklarımız zenginliğimiz', 'Eşit haklar, eşit yaşam', 'Engelsiz bir şehir için', 'Hayatı birlikte kolaylaştıralım'],
  ],
};

List<Design> daySuggestions(SpecialDay day) {
  final out = <Design>[];
  final key = day.name.toLowerCase();
  for (final t in allTemplates) {
    final text = t.layers.map((l) => l.text).join(' ').toLowerCase();
    if (t.name.toLowerCase() == key || text.contains(key)) out.add(t);
  }
  final b = bayramBul(gunBayram[day.name] ?? '');
  if (b != null && b.gorsel > 0) {
    // Aynı fotoğraflı hazır şablonları ikinci kez gösterme.
    out.removeWhere((t) => t.category == b.ad);
    out.addAll(bayramTasarimlari(b, kicker: dayLabel(day.date)));
    return out;
  }
  final pair = _gunOnerileri[day.name] ??
      [
        ['gece_026', 'gece_014', 'gece_028', 'gece_037'],
        [day.name, '${day.name} kutlu olsun', 'Bu anlamlı günde', 'Hep birlikte'],
      ];
  final bgs = pair[0], msgs = pair[1];
  final lookOrder = [0, 2, 1, 3, 5, 4];
  for (var i = 0; i < msgs.length; i++) {
    final d = _t('${day.name} ${i + 1}', 'Özel günler', dayLabel(day.date),
        msgs[i], '', 6, lookOrder[i % lookOrder.length], 'plain',
        asset: bgs[i % bgs.length], y: 0.62);
    out.add(d);
  }
  return out;
}
