/// Titik interaktif pada model 3D candi atau arca.
/// Koordinat `rx`, `ry`, `rz` relatif terhadap bounding-box model (-0.5 .. +0.5)
/// agar selalu pas di segala skala `.glb`.
class Candi3DHotspot {
  final String id;
  final String label;
  final String subtitle;
  final String description;
  final double rx;
  final double ry;
  final double rz;
  final double nx;
  final double ny;
  final double nz;
  final String cameraOrbit;
  final bool isInteriorPortal;
  final String? portalArcaId;

  const Candi3DHotspot({
    required this.id,
    required this.label,
    required this.subtitle,
    required this.description,
    required this.rx,
    required this.ry,
    required this.rz,
    this.nx = 0.0,
    this.ny = 0.25,
    this.nz = 1.0,
    required this.cameraOrbit,
    this.isInteriorPortal = false,
    this.portalArcaId,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'rx': rx,
        'ry': ry,
        'rz': rz,
        'nx': nx,
        'ny': ny,
        'nz': nz,
        'orbit': cameraOrbit,
        'isPortal': isInteriorPortal,
      };
}

/// Model 3D arca di dalam bilik candi beserta posisi & ukurannya di ruang 3D.
class Candi3DArca {
  final String id;
  final String name;
  final String shortLabel;
  final String roleTitle;
  final String positionLabel;
  final String modelUrl;
  final String description;
  final double posX;
  final double posZ;
  final double targetHeight;
  final double pedestalHeight;
  final double rotY;
  final List<Candi3DHotspot> hotspots;

  const Candi3DArca({
    required this.id,
    required this.name,
    required this.shortLabel,
    required this.roleTitle,
    required this.positionLabel,
    required this.modelUrl,
    required this.description,
    this.posX = 0.0,
    this.posZ = 0.0,
    this.targetHeight = 2.3,
    this.pedestalHeight = 0.24,
    this.rotY = 0.0,
    this.hotspots = const [],
  });

  Map<String, dynamic> toChamberJson() => {
        'id': id,
        'name': name,
        'shortLabel': shortLabel,
        'positionLabel': positionLabel,
        'modelUrl': modelUrl,
        'posX': posX,
        'posZ': posZ,
        'targetHeight': targetHeight,
        'pedestalHeight': pedestalHeight,
        'rotY': rotY,
      };
}

/// Model terstruktur untuk data 9 Candi Tanah Jawa pada tampilan Jelajah 3D.
class Candi3DItem {
  final String id;
  final String orderNumber; // '01', '02', dst.
  final String region; // 'MAGELANG', 'KLATEN', dst.
  final String name; // 'Borobudur', 'Mendut', dst.
  final String categoryEra; // 'Buddha · Abad VIII–X'
  final String imageUrl;
  final String? modelUrl; // null jika belum ada model GLB di Supabase
  final bool hasRealGlb; // true hanya jika file GLB nyata sudah ada di Supabase
  final String description;
  final String? interiorTitle;
  final String? interiorSubtitle;
  final String? interiorDescription;
  final List<Candi3DHotspot> exteriorHotspots;
  final List<Candi3DArca> interiorArcas;

  const Candi3DItem({
    required this.id,
    required this.orderNumber,
    required this.region,
    required this.name,
    required this.categoryEra,
    required this.imageUrl,
    this.modelUrl,
    this.hasRealGlb = false,
    required this.description,
    this.interiorTitle,
    this.interiorSubtitle,
    this.interiorDescription,
    this.exteriorHotspots = const [],
    this.interiorArcas = const [],
  });

  bool get hasInteriorArca => interiorArcas.isNotEmpty;

  static const String borobudurGlbUrl =
      'https://oxfzvwebbbemmvrmmuxj.supabase.co/storage/v1/object/public/3d_models/borobudur.glb';
  static const String mendutGlbUrl =
      'https://oxfzvwebbbemmvrmmuxj.supabase.co/storage/v1/object/public/3d_models/mendut.glb';
  static const String pawonGlbUrl =
      'https://oxfzvwebbbemmvrmmuxj.supabase.co/storage/v1/object/public/3d_models/pawon.glb';
  static const String gedongGlbUrl =
      'https://oxfzvwebbbemmvrmmuxj.supabase.co/storage/v1/object/public/3d_models/gedong.glb';
  static const String plaosanGlbUrl =
      'https://oxfzvwebbbemmvrmmuxj.supabase.co/storage/v1/object/public/3d_models/plaosan.glb';
  static const String sewuGlbUrl =
      'https://oxfzvwebbbemmvrmmuxj.supabase.co/storage/v1/object/public/3d_models/sewu.glb';
  static const String sukuhGlbUrl =
      'https://oxfzvwebbbemmvrmmuxj.supabase.co/storage/v1/object/public/3d_models/sukuh.glb';
  static const String cethoGlbUrl =
      'https://oxfzvwebbbemmvrmmuxj.supabase.co/storage/v1/object/public/3d_models/cetho.glb';
  static const String prambananGlbUrl =
      'https://oxfzvwebbbemmvrmmuxj.supabase.co/storage/v1/object/public/3d_models/Prambanan.glb';

  // Arca Borobudur
  static const String borobudurDhyaniBuddhaGlbUrl =
      'https://oxfzvwebbbemmvrmmuxj.supabase.co/storage/v1/object/public/3d_arca/borobudur/Dhyani%20Buddha%20Borobudur.glb';

  // Arca Mendut
  static const String mendutVairocanaGlbUrl =
      'https://oxfzvwebbbemmvrmmuxj.supabase.co/storage/v1/object/public/3d_arca/mendut/Buddha%20Vairocana%20mendut.glb';
  static const String mendutAvalokitesvaraGlbUrl =
      'https://oxfzvwebbbemmvrmmuxj.supabase.co/storage/v1/object/public/3d_arca/mendut/Bodhisattva%20Avalokitesvara%20mendut.glb';
  static const String mendutVajrapaniGlbUrl =
      'https://oxfzvwebbbemmvrmmuxj.supabase.co/storage/v1/object/public/3d_arca/mendut/Bodhisattva%20Vajrapani%20mendut.glb';

  // Arca Plaosan
  static const String plaosanBodhisattvaGlbUrl =
      'https://oxfzvwebbbemmvrmmuxj.supabase.co/storage/v1/object/public/3d_arca/plaosan/Bodhisattva%20plaosan.glb';

  // 7 Arca Prambanan
  static const String prambananSiwaGlbUrl =
      'https://oxfzvwebbbemmvrmmuxj.supabase.co/storage/v1/object/public/3d_arca/prambanan/siwaMahadewaPrambanan.glb';
  static const String prambananDurgaGlbUrl =
      'https://oxfzvwebbbemmvrmmuxj.supabase.co/storage/v1/object/public/3d_arca/prambanan/Durga%20Mahisasuramardini%20prambanan.glb';
  static const String prambananGaneshaGlbUrl =
      'https://oxfzvwebbbemmvrmmuxj.supabase.co/storage/v1/object/public/3d_arca/prambanan/ganeshaPrambanan.glb';
  static const String prambananAgastyaGlbUrl =
      'https://oxfzvwebbbemmvrmmuxj.supabase.co/storage/v1/object/public/3d_arca/prambanan/agastyPrambanan.glb';
  static const String prambananBrahmaGlbUrl =
      'https://oxfzvwebbbemmvrmmuxj.supabase.co/storage/v1/object/public/3d_arca/prambanan/dewaBrahmaPrambanan.glb';
  static const String prambananWisnuGlbUrl =
      'https://oxfzvwebbbemmvrmmuxj.supabase.co/storage/v1/object/public/3d_arca/prambanan/dewaWisnuPrambanan.glb';
  static const String prambananNandiGlbUrl =
      'https://oxfzvwebbbemmvrmmuxj.supabase.co/storage/v1/object/public/3d_arca/prambanan/lembuNandiPrambanan.glb';

  static const List<Candi3DHotspot> _defaultExteriorHotspots = [
    Candi3DHotspot(
      id: 'atap',
      label: 'Puncak Atap',
      subtitle: 'Mahkota & Stupa / Ratna',
      description:
          'Bagian puncak melambangkan ranah spiritual tertinggi tempat bersatunya ajaran suci dan kesempurnaan kosmologi candi.',
      rx: 0.0,
      ry: 0.40,
      rz: 0.12,
      nx: 0.0,
      ny: 0.7,
      nz: 0.6,
      cameraOrbit: '25deg 55deg 68%',
    ),
    Candi3DHotspot(
      id: 'tubuh',
      label: 'Tubuh & Relief',
      subtitle: 'Dinding Narasi & Relung',
      description:
          'Tubuh candi memuat panel relief naratif, ukiran kala-makara, dan relung suci yang menceritakan ajaran moral maupun kisah kepahlawanan.',
      rx: 0.40,
      ry: 0.02,
      rz: 0.16,
      nx: 0.8,
      ny: 0.2,
      nz: 0.5,
      cameraOrbit: '68deg 75deg 68%',
    ),
    Candi3DHotspot(
      id: 'kaki',
      label: 'Kaki & Batur',
      subtitle: 'Fondasi & Tangga Masuk',
      description:
          'Struktur dasar bersusun balok batu andesit yang saling mengunci rapat tanpa semen, berfungsi menjaga kestabilan dan batas area sakral.',
      rx: -0.32,
      ry: -0.34,
      rz: 0.34,
      nx: -0.5,
      ny: 0.2,
      nz: 0.8,
      cameraOrbit: '-35deg 82deg 70%',
    ),
  ];

  static const List<Candi3DHotspot> _mendutExteriorHotspots = [
    Candi3DHotspot(
      id: 'atap_stupa',
      label: 'Atap Stupa',
      subtitle: '3 Tingkatan · 48 Stupa Kecil',
      description:
          'Atap Candi Mendut tersusun dalam tiga tingkatan persegi bertumpuk yang dihiasi 48 stupa kecil, melambangkan tingkatan ranah surgawi Buddha Mahayana.',
      rx: 0.0,
      ry: 0.42,
      rz: 0.12,
      nx: 0.0,
      ny: 0.75,
      nz: 0.6,
      cameraOrbit: '24deg 56deg 66%',
    ),
    Candi3DHotspot(
      id: 'tubuh_relief',
      label: 'Tubuh & Relief',
      subtitle: 'Panel Bodhisattva, Hariti & Kuwera',
      description:
          'Dinding luar tubuh candi dipahat penuh relief Bodhisattva, Kuwera (lambang kemakmuran), Hariti, serta fabel Pancatantra dan Jataka sarat pesan moral.',
      rx: 0.42,
      ry: 0.04,
      rz: 0.15,
      nx: 0.9,
      ny: 0.2,
      nz: 0.4,
      cameraOrbit: '68deg 75deg 66%',
    ),
    Candi3DHotspot(
      id: 'pintu_bilik',
      label: 'Bilik Dalam',
      subtitle: 'Pintu Ruang Suci · 3 Arca Monolit',
      description:
          'Lorong masuk menuju ruang dalam (garbhagrha) Candi Mendut yang menyimpan 3 arca batu monolit besar: Buddha Vairocana di tengah, Bodhisattva Avalokitesvara di kiri, dan Bodhisattva Vajrapani di kanan.',
      rx: 0.0,
      ry: -0.02,
      rz: 0.46,
      nx: 0.0,
      ny: 0.2,
      nz: 1.0,
      cameraOrbit: '0deg 78deg 58%',
      isInteriorPortal: true,
    ),
    Candi3DHotspot(
      id: 'kaki_tangga',
      label: 'Kaki & Tangga',
      subtitle: 'Batur Tinggi & Pipi Tangga Makara',
      description:
          'Batur kaki candi menjulang sekitar 3,7 meter dengan tangga batu berukir kepala Makara dan panel-panel kisah kebijaksanaan sebelum peziarah memasuki bilik suci.',
      rx: -0.34,
      ry: -0.36,
      rz: 0.34,
      nx: -0.5,
      ny: 0.2,
      nz: 0.8,
      cameraOrbit: '-38deg 82deg 70%',
    ),
  ];

  /// 3 Arca Monolit dalam 1 Bilik Utama Candi Mendut:
  /// - Kiri: Bodhisattva Avalokitesvara
  /// - Tengah: Buddha Vairocana (di atas singgasana)
  /// - Kanan: Bodhisattva Vajrapani
  static const List<Candi3DArca> _mendutInteriorArcas = [
    Candi3DArca(
      id: 'mendut_avalokitesvara',
      name: 'Bodhisattva Avalokitesvara',
      shortLabel: 'Avalokitesvara',
      roleTitle: 'Pelindung Welas Asih (Padmapani)',
      positionLabel: 'SEBELAH KIRI BILIK',
      modelUrl: mendutAvalokitesvaraGlbUrl,
      posX: -1.75,
      posZ: 0.22,
      targetHeight: 2.20,
      pedestalHeight: 0.24,
      rotY: 0.16,
      description:
          'Arca Bodhisattva Avalokitesvara di sebelah kiri bilik utama (±2,5 m), duduk dalam sikap Lalitasana di atas teratai ganda dengan mahkota berukir Buddha Amitabha sebagai lambang welas asih.',
    ),
    Candi3DArca(
      id: 'mendut_vairocana',
      name: 'Buddha Vairocana',
      shortLabel: 'Buddha Vairocana',
      roleTitle: 'Arca Utama · Pemutar Roda Dharma',
      positionLabel: 'TENGAH · ATAS SINGGASANA',
      modelUrl: mendutVairocanaGlbUrl,
      posX: 0.0,
      posZ: -0.22,
      targetHeight: 2.85,
      pedestalHeight: 0.44,
      rotY: 0.0,
      description:
          'Arca utama Dhyani Buddha Vairocana setinggi ±3 meter duduk megah di tengah bilik di atas singgasana berhias dua singa, dalam posisi Bhadrasana dengan mudra Dharmacakramudra.',
    ),
    Candi3DArca(
      id: 'mendut_vajrapani',
      name: 'Bodhisattva Vajrapani',
      shortLabel: 'Vajrapani',
      roleTitle: 'Penjaga Keteguhan Dharma',
      positionLabel: 'SEBELAH KANAN BILIK',
      modelUrl: mendutVajrapaniGlbUrl,
      posX: 1.75,
      posZ: 0.22,
      targetHeight: 2.20,
      pedestalHeight: 0.24,
      rotY: -0.16,
      description:
          'Arca Bodhisattva Vajrapani di sebelah kanan bilik utama (±2,5 m), bermahkota tinggi dan mengenakan perhiasan keagungan sebagai lambang keteguhan kebijaksanaan (bajra) pelindung dharma.',
    ),
  ];

  static const List<Candi3DHotspot> _borobudurExteriorHotspots = [
    Candi3DHotspot(
      id: 'borobudur_stupa_induk',
      label: 'Stupa Induk',
      subtitle: 'Arupadhatu · Puncak Pencerahan',
      description:
          'Stupa induk terbesar di puncak Arupadhatu melambangkan kesempurnaan nirwana, dikelilingi 72 stupa terawang yang menyimpan arca Dhyani Buddha.',
      rx: 0.0,
      ry: 0.42,
      rz: 0.0,
      nx: 0.0,
      ny: 0.85,
      nz: 0.5,
      cameraOrbit: '20deg 52deg 64%',
    ),
    Candi3DHotspot(
      id: 'borobudur_relung_arca',
      label: 'Relung Dhyani Buddha',
      subtitle: '504 Arca Buddha · 6 Mudra',
      description:
          'Ratusan relung dan stupa terawang di Borobudur menaungi arca Dhyani Buddha dalam posisi duduk bersila dengan mudra berbeda sesuai arah mata angin.',
      rx: 0.24,
      ry: 0.14,
      rz: 0.24,
      nx: 0.65,
      ny: 0.35,
      nz: 0.65,
      cameraOrbit: '45deg 62deg 60%',
      isInteriorPortal: true,
      portalArcaId: 'borobudur_dhyani_buddha',
    ),
    Candi3DHotspot(
      id: 'borobudur_rupadhatu',
      label: 'Lorong Rupadhatu',
      subtitle: '1.460 Panel Relief Naratif',
      description:
          'Empat tingkat lorong persegi yang dihiasi relief Lalitavistara, Jataka, Avadana, dan Gandavyuha tentang perjalanan spiritual menuju kebijaksanaan.',
      rx: -0.34,
      ry: -0.06,
      rz: 0.28,
      nx: -0.6,
      ny: 0.25,
      nz: 0.75,
      cameraOrbit: '-42deg 74deg 66%',
    ),
    Candi3DHotspot(
      id: 'borobudur_kamadhatu',
      label: 'Kaki Kamadhatu',
      subtitle: 'Fondasi & Hukum Sebab-Akibat',
      description:
          'Bagian kaki candi melambangkan dunia hawa nafsu (Kamadhatu) dengan panel relief Karmawibhangga yang sebagian tersembunyi di balik struktur penguat batu.',
      rx: 0.0,
      ry: -0.36,
      rz: 0.42,
      nx: 0.0,
      ny: 0.2,
      nz: 1.0,
      cameraOrbit: '0deg 80deg 72%',
    ),
  ];

  static const List<Candi3DArca> _borobudurInteriorArcas = [
    Candi3DArca(
      id: 'borobudur_dhyani_buddha',
      name: 'Dhyani Buddha Borobudur',
      shortLabel: 'Dhyani Buddha',
      roleTitle: 'Arca Stupa Terawang & Relung',
      positionLabel: 'RELUNG & STUPA TERAWANG',
      modelUrl: borobudurDhyaniBuddhaGlbUrl,
      posX: 0.0,
      posZ: 0.0,
      targetHeight: 2.55,
      pedestalHeight: 0.36,
      rotY: 0.0,
      description:
          'Arca Dhyani Buddha dipahat dari batu andesit dalam sikap padmasana di atas lapik teratai dengan ekspresi tenang, menjadi simbol pencerahan spiritual di teras Rupadhatu dan Arupadhatu Borobudur.',
    ),
  ];

  static const List<Candi3DHotspot> _plaosanExteriorHotspots = [
    Candi3DHotspot(
      id: 'plaosan_atap_stupa',
      label: 'Atap Stupa Kembar',
      subtitle: 'Harmoni Arsitektur Buddha–Hindu',
      description:
          'Atap bersusun Candi Plaosan berhias barisan stupa ramping di atas bangunan berdenah tinggi, mencerminkan perpaduan budaya Syailendra dan Sanjaya.',
      rx: 0.0,
      ry: 0.40,
      rz: 0.08,
      nx: 0.0,
      ny: 0.8,
      nz: 0.5,
      cameraOrbit: '24deg 55deg 66%',
    ),
    Candi3DHotspot(
      id: 'plaosan_bilik_arca',
      label: 'Bilik Arca Bodhisattva',
      subtitle: 'Ruang Suci Candi Induk',
      description:
          'Bilik dalam Candi Plaosan Lor menaungi arca-arca Bodhisattva berukir halus dengan aura kemuliaan yang mengapit tahta Buddha di tengah ruangan.',
      rx: 0.0,
      ry: 0.02,
      rz: 0.40,
      nx: 0.0,
      ny: 0.25,
      nz: 1.0,
      cameraOrbit: '8deg 74deg 58%',
      isInteriorPortal: true,
      portalArcaId: 'plaosan_bodhisattva',
    ),
    Candi3DHotspot(
      id: 'plaosan_kaki',
      label: 'Kaki & Teras Candi',
      subtitle: 'Fondasi & Relung Dinding',
      description:
          'Struktur kaki dan tubuh candi dihiasi relief Bodhisattva, tokoh penyumbang (donor) kerajaan, serta hiasan kala-makara yang anggun di atas ambang pintu.',
      rx: -0.34,
      ry: -0.32,
      rz: 0.30,
      nx: -0.6,
      ny: 0.2,
      nz: 0.8,
      cameraOrbit: '-38deg 80deg 68%',
    ),
  ];

  static const List<Candi3DArca> _plaosanInteriorArcas = [
    Candi3DArca(
      id: 'plaosan_bodhisattva',
      name: 'Bodhisattva Plaosan',
      shortLabel: 'Bodhisattva',
      roleTitle: 'Arca Utama Bilik Candi Induk',
      positionLabel: 'BILIK UTAMA CANDI PLAOSAN',
      modelUrl: plaosanBodhisattvaGlbUrl,
      posX: 0.0,
      posZ: 0.0,
      targetHeight: 2.55,
      pedestalHeight: 0.36,
      rotY: 0.0,
      description:
          'Arca Bodhisattva di Candi Plaosan dikenal sebagai salah satu mahakarya seni pahat Jawa Klasik abad ke-9, tampil dengan proporsi anggun, mahkota tinggi, dan sikap duduk meditatif yang lembut.',
    ),
  ];

  /// 7 Tanda Interaktif Eksterior Kompleks Prambanan (disesuaikan langsung
  /// dengan posisi menara pada model `Prambanan.glb`).
  static const List<Candi3DHotspot> _prambananExteriorHotspots = [
    Candi3DHotspot(
      id: 'prambanan_siwa_utama',
      label: 'Candi Siwa (Utama)',
      subtitle: 'Bilik Utama · Arca Siwa Mahadewa',
      description:
          'Menara induk tertinggi (±47 m) di pusat kompleks Prambanan. Bilik utamanya menghadap timur dan menyimpan arca agung Siwa Mahadewa setinggi ±3 meter di atas yoni.',
      rx: 0.0,
      ry: 0.26,
      rz: -0.14,
      nx: 0.0,
      ny: 0.55,
      nz: 0.85,
      cameraOrbit: '14deg 58deg 58%',
      isInteriorPortal: true,
      portalArcaId: 'prambanan_siwa',
    ),
    Candi3DHotspot(
      id: 'prambanan_siwa_utara',
      label: 'Bilik Utara · Durga',
      subtitle: 'Candi Siwa - Bilik Utara',
      description:
          'Bilik di sisi utara Candi Siwa menyimpan arca Durga Mahisasuramardini (dikenal dalam legenda sebagai Roro Jonggrang) yang berdiri gagah menaklukkan raksasa kerbau Mahisasura.',
      rx: 0.13,
      ry: 0.02,
      rz: -0.20,
      nx: 0.9,
      ny: 0.3,
      nz: 0.2,
      cameraOrbit: '72deg 64deg 58%',
      isInteriorPortal: true,
      portalArcaId: 'prambanan_durga',
    ),
    Candi3DHotspot(
      id: 'prambanan_siwa_barat',
      label: 'Bilik Barat · Ganesha',
      subtitle: 'Candi Siwa - Bilik Barat',
      description:
          'Bilik di sisi barat (belakang) Candi Siwa menaungi arca Ganesha, dewa berkepala gajah yang dipuja sebagai lambang kebijaksanaan dan penyingkir rintangan.',
      rx: 0.0,
      ry: 0.02,
      rz: -0.34,
      nx: 0.0,
      ny: 0.35,
      nz: -0.95,
      cameraOrbit: '180deg 64deg 58%',
      isInteriorPortal: true,
      portalArcaId: 'prambanan_ganesha',
    ),
    Candi3DHotspot(
      id: 'prambanan_siwa_selatan',
      label: 'Bilik Selatan · Agastya',
      subtitle: 'Candi Siwa - Bilik Selatan',
      description:
          'Bilik di sisi selatan Candi Siwa menyimpan arca Resi Agastya (Siwa Mahaguru), guru suci berjanggut yang membawa kendi air suci (kamandalu) dan trisula.',
      rx: -0.13,
      ry: 0.02,
      rz: -0.20,
      nx: -0.9,
      ny: 0.3,
      nz: 0.2,
      cameraOrbit: '-72deg 64deg 58%',
      isInteriorPortal: true,
      portalArcaId: 'prambanan_agastya',
    ),
    Candi3DHotspot(
      id: 'prambanan_brahma',
      label: 'Candi Brahma',
      subtitle: 'Sisi Selatan · Arca Dewa Brahma',
      description:
          'Berdiri di sebelah selatan Candi Siwa setinggi ±33 meter. Di dalam biliknya bersemayam arca Dewa Brahma bermuka empat sebagai dewa pencipta semesta.',
      rx: -0.32,
      ry: 0.14,
      rz: -0.20,
      nx: -0.45,
      ny: 0.5,
      nz: 0.75,
      cameraOrbit: '-42deg 60deg 62%',
      isInteriorPortal: true,
      portalArcaId: 'prambanan_brahma',
    ),
    Candi3DHotspot(
      id: 'prambanan_wisnu',
      label: 'Candi Wisnu',
      subtitle: 'Sisi Utara · Arca Dewa Wisnu',
      description:
          'Berdiri di sebelah utara Candi Siwa setinggi ±33 meter. Biliknya menyimpan arca Dewa Wisnu bertangan empat sebagai dewa pemelihara alam semesta.',
      rx: 0.32,
      ry: 0.14,
      rz: -0.20,
      nx: 0.45,
      ny: 0.5,
      nz: 0.75,
      cameraOrbit: '42deg 60deg 62%',
      isInteriorPortal: true,
      portalArcaId: 'prambanan_wisnu',
    ),
    Candi3DHotspot(
      id: 'prambanan_nandi',
      label: 'Candi Nandi',
      subtitle: 'Depan Candi Siwa · Arca Lembu Nandi',
      description:
          'Berdiri tepat di hadapan Candi Siwa sebagai candi wahana. Di dalamnya tersimpan arca Lembu Nandi dalam posisi duduk bersimpuh menghadap Candi Siwa.',
      rx: 0.0,
      ry: 0.04,
      rz: 0.19,
      nx: 0.0,
      ny: 0.45,
      nz: 0.9,
      cameraOrbit: '18deg 64deg 58%',
      isInteriorPortal: true,
      portalArcaId: 'prambanan_nandi',
    ),
  ];

  /// 7 Arca Kompleks Candi Prambanan sesuai letak biliknya:
  /// - Candi Siwa (bilik utama, utara, barat, selatan)
  /// - Candi Brahma (selatan)
  /// - Candi Wisnu (utara)
  /// - Candi Nandi (depan Candi Siwa)
  static const List<Candi3DArca> _prambananInteriorArcas = [
    Candi3DArca(
      id: 'prambanan_siwa',
      name: 'Siwa Mahadewa',
      shortLabel: 'Siwa Mahadewa',
      roleTitle: 'Dewa Tertinggi · Pelebur & Pembaru',
      positionLabel: 'CANDI SIWA · BILIK UTAMA',
      modelUrl: prambananSiwaGlbUrl,
      posX: 0.0,
      posZ: -0.25,
      targetHeight: 2.75,
      pedestalHeight: 0.44,
      rotY: 0.0,
      description:
          'Arca utama Siwa Mahadewa berdiri megah di bilik utama (tengah) Candi Siwa di atas lapik teratai dan yoni, bertangan empat membawa tasbih, kebutan lalat, serta berhias bulan sabit dan tengkorak di mahkotanya.',
    ),
    Candi3DArca(
      id: 'prambanan_durga',
      name: 'Durga Mahisasuramardini',
      shortLabel: 'Durga',
      roleTitle: 'Dewi Kemenangan atas Mahisasura',
      positionLabel: 'CANDI SIWA · BILIK UTARA',
      modelUrl: prambananDurgaGlbUrl,
      posX: 1.75,
      posZ: -1.65,
      targetHeight: 2.15,
      pedestalHeight: 0.28,
      rotY: -0.22,
      description:
          'Arca Durga Mahisasuramardini menempati bilik utara Candi Siwa, digambarkan bertangan delapan berdiri di atas lembu Mahisa saat mengalahkan raksasa Asura.',
    ),
    Candi3DArca(
      id: 'prambanan_ganesha',
      name: 'Ganesha',
      shortLabel: 'Ganesha',
      roleTitle: 'Dewa Kebijaksanaan & Penolak Bala',
      positionLabel: 'CANDI SIWA · BILIK BARAT',
      modelUrl: prambananGaneshaGlbUrl,
      posX: 0.0,
      posZ: -2.40,
      targetHeight: 2.05,
      pedestalHeight: 0.28,
      rotY: 0.0,
      description:
          'Arca Ganesha menempati bilik barat (belakang) Candi Siwa, putra Dewa Siwa dan Dewi Parwati berkepala gajah yang dipuja sebagai pelindung ilmu pengetahuan dan penyingkir rintangan.',
    ),
    Candi3DArca(
      id: 'prambanan_agastya',
      name: 'Agastya',
      shortLabel: 'Agastya',
      roleTitle: 'Mahaguru & Resi Suci',
      positionLabel: 'CANDI SIWA · BILIK SELATAN',
      modelUrl: prambananAgastyaGlbUrl,
      posX: -1.75,
      posZ: -1.65,
      targetHeight: 2.10,
      pedestalHeight: 0.28,
      rotY: 0.22,
      description:
          'Arca Resi Agastya (manifestasi Siwa sebagai Mahaguru) menempati bilik selatan Candi Siwa, tampil berjanggut dan berperut tambun membawa kendi kamandalu serta trisula.',
    ),
    Candi3DArca(
      id: 'prambanan_brahma',
      name: 'Dewa Brahma',
      shortLabel: 'Dewa Brahma',
      roleTitle: 'Trimurti · Dewa Pencipta',
      positionLabel: 'CANDI BRAHMA (SELATAN)',
      modelUrl: prambananBrahmaGlbUrl,
      posX: -3.45,
      posZ: 0.25,
      targetHeight: 2.35,
      pedestalHeight: 0.34,
      rotY: 0.28,
      description:
          'Arca Dewa Brahma bersemayam di bilik Candi Brahma di sisi selatan Candi Siwa, tampil dengan empat wajah menghadap empat penjuru mata angin sebagai simbol kemahatahuan sang Pencipta.',
    ),
    Candi3DArca(
      id: 'prambanan_wisnu',
      name: 'Dewa Wisnu',
      shortLabel: 'Dewa Wisnu',
      roleTitle: 'Trimurti · Dewa Pemelihara',
      positionLabel: 'CANDI WISNU (UTARA)',
      modelUrl: prambananWisnuGlbUrl,
      posX: 3.45,
      posZ: 0.25,
      targetHeight: 2.35,
      pedestalHeight: 0.34,
      rotY: -0.28,
      description:
          'Arca Dewa Wisnu bersemayam di bilik Candi Wisnu di sisi utara Candi Siwa, bertangan empat memegang cakra, sangkha (kerang), gada, dan kuncup teratai sebagai pemelihara keseimbangan alam.',
    ),
    Candi3DArca(
      id: 'prambanan_nandi',
      name: 'Lembu Nandi',
      shortLabel: 'Lembu Nandi',
      roleTitle: 'Wahana Suci Dewa Siwa',
      positionLabel: 'CANDI NANDI (DEPAN SIWA)',
      modelUrl: prambananNandiGlbUrl,
      posX: 0.0,
      posZ: 2.25,
      targetHeight: 1.55,
      pedestalHeight: 0.24,
      rotY: 2.65,
      description:
          'Arca Lembu Nandi bersemayam di Candi Nandi tepat di hadapan Candi Siwa, dipahat dalam posisi bersimpuh gagah menghadap ke arah bilik utama Dewa Siwa sebagai kendaraan suci-Nya.',
    ),
  ];

  /// Daftar lengkap 9 Candi Tanah Jawa beserta metadata bagian interaktifnya.
  static const List<Candi3DItem> list = [
    Candi3DItem(
      id: 'borobudur',
      orderNumber: '01',
      region: 'MAGELANG',
      name: 'Borobudur',
      categoryEra: 'BUDDHA • ABAD VIII–X',
      imageUrl: 'assets/images/3d_thumbs/borobudur.png',
      modelUrl: borobudurGlbUrl,
      hasRealGlb: true,
      description:
          'Punden berundak Mahayana terbesar di dunia. Struktur kosmologi Kamadhatu, Rupadhatu, hingga Arupadhatu.',
      interiorTitle: 'Arca Dhyani Buddha Borobudur',
      interiorSubtitle: 'Relung & Stupa Terawang',
      interiorDescription:
          'Borobudur memiliki 504 arca Dhyani Buddha yang tersebar di relung Rupadhatu dan 72 stupa terawang Arupadhatu. Putar untuk mengamati detail pahatan batu andesitnya.',
      exteriorHotspots: _borobudurExteriorHotspots,
      interiorArcas: _borobudurInteriorArcas,
    ),
    Candi3DItem(
      id: 'mendut',
      orderNumber: '02',
      region: 'MAGELANG',
      name: 'Mendut',
      categoryEra: 'BUDDHA • ABAD IX',
      imageUrl: 'assets/images/3d_thumbs/mendut.png',
      modelUrl: mendutGlbUrl,
      hasRealGlb: true,
      description:
          'Memiliki tiga arca batu monolit berukuran besar di ruang bilik utama (Buddha Vairocana, Avalokitesvara, dan Vajrapani) serta relief ajaran Buddha.',
      interiorTitle: '3 Arca Bilik Utama Mendut',
      interiorSubtitle: 'Posisi: Kiri · Tengah · Kanan',
      interiorDescription:
          'Terdapat 3 arca batu monolit besar: Buddha Vairocana di tengah di atas singgasana, Bodhisattva Avalokitesvara di sebelah kiri, dan Bodhisattva Vajrapani di sebelah kanan. Ketuk salah satu arca untuk memperbesar.',
      exteriorHotspots: _mendutExteriorHotspots,
      interiorArcas: _mendutInteriorArcas,
    ),
    Candi3DItem(
      id: 'pawon',
      orderNumber: '03',
      region: 'BROJONALAN',
      name: 'Pawon',
      categoryEra: 'BUDDHA • ABAD VIII',
      imageUrl: 'assets/images/3d_thumbs/pawon.png',
      modelUrl: pawonGlbUrl,
      hasRealGlb: true,
      description:
          'Candi Pawon dipercaya menjadi penghubung spiritual dalam poros Borobudur–Mendut–Pawon serta berhias relief Kalpataru.',
      exteriorHotspots: _defaultExteriorHotspots,
    ),
    Candi3DItem(
      id: 'gedong_songo',
      orderNumber: '04',
      region: 'KABUPATEN SEMARANG',
      name: 'Gedong Songo',
      categoryEra: 'HINDU • ABAD VIII–IX',
      imageUrl: 'assets/images/3d_thumbs/gedong_songo.png',
      modelUrl: gedongGlbUrl,
      hasRealGlb: true,
      description:
          'Berasal dari bahasa Jawa gedong (bangunan) dan songo (sembilan), merujuk pada gugusan candi Hindu di lereng Gunung Ungaran.',
      exteriorHotspots: _defaultExteriorHotspots,
    ),
    Candi3DItem(
      id: 'plaosan',
      orderNumber: '05',
      region: 'KLATEN',
      name: 'Plaosan',
      categoryEra: 'BUDDHA • ABAD IX',
      imageUrl: 'assets/images/3d_thumbs/plaosan.png',
      modelUrl: plaosanGlbUrl,
      hasRealGlb: true,
      description:
          'Kerap disebut "Candi Kembar" karena memiliki dua candi induk berderet yang memadukan arsitektur Buddha dan Hindu.',
      interiorTitle: 'Arca Bodhisattva Plaosan',
      interiorSubtitle: 'Bilik Utama Candi Kembar',
      interiorDescription:
          'Bilik utama Candi Plaosan menyimpan arca Bodhisattva berukir halus yang mencerminkan puncak estetika seni pahat Jawa Klasik abad ke-9.',
      exteriorHotspots: _plaosanExteriorHotspots,
      interiorArcas: _plaosanInteriorArcas,
    ),
    Candi3DItem(
      id: 'sewu',
      orderNumber: '06',
      region: 'KLATEN',
      name: 'Sewu',
      categoryEra: 'BUDDHA • ABAD VIII',
      imageUrl: 'assets/images/3d_thumbs/sewu.png',
      modelUrl: sewuGlbUrl,
      hasRealGlb: true,
      description:
          'Kata sewu berarti "seribu" dalam bahasa Jawa, kompleks candi Buddha Manjusrigrha yang dijaga sepasang arca Dwarapala.',
      exteriorHotspots: _defaultExteriorHotspots,
    ),
    Candi3DItem(
      id: 'sukuh',
      orderNumber: '07',
      region: 'KARANGANYAR',
      name: 'Sukuh',
      categoryEra: 'HINDU • ABAD XV',
      imageUrl: 'assets/images/3d_thumbs/sukuh.png',
      modelUrl: sukuhGlbUrl,
      hasRealGlb: true,
      description:
          'Terdiri atas tiga teras berundak menghadap barat dengan bangunan utama berbentuk piramida trapesium yang unik.',
      exteriorHotspots: _defaultExteriorHotspots,
    ),
    Candi3DItem(
      id: 'cetho',
      orderNumber: '08',
      region: 'KARANGANYAR',
      name: 'Cetho',
      categoryEra: 'HINDU • ABAD XV',
      imageUrl: 'assets/images/3d_thumbs/cetho.png',
      modelUrl: cethoGlbUrl,
      hasRealGlb: true,
      description:
          'Berdiri di ketinggian lereng Lawu sebagai tempat ruwatan dan pemujaan dengan 13 teras berundak.',
      exteriorHotspots: _defaultExteriorHotspots,
    ),
    Candi3DItem(
      id: 'prambanan',
      orderNumber: '09',
      region: 'KLATEN',
      name: 'Prambanan',
      categoryEra: 'HINDU • ABAD IX',
      imageUrl: 'assets/images/3d_thumbs/prambanan.png',
      modelUrl: prambananGlbUrl,
      hasRealGlb: true,
      description:
          'Mahakarya arsitektur Hindu Trimurti yang didirikan pada masa Kerajaan Mataram Kuno dan menjulang hingga 47 meter.',
      interiorTitle: '7 Arca Bilik Kompleks Prambanan',
      interiorSubtitle: 'Candi Siwa · Brahma · Wisnu · Nandi',
      interiorDescription:
          'Kompleks Trimurti Prambanan menyimpan 7 arca utama: Siwa Mahadewa, Durga, Ganesha, dan Agastya di 4 bilik Candi Siwa; Dewa Brahma di Candi Brahma; Dewa Wisnu di Candi Wisnu; serta Lembu Nandi di Candi Nandi.',
      exteriorHotspots: _prambananExteriorHotspots,
      interiorArcas: _prambananInteriorArcas,
    ),
  ];
}
