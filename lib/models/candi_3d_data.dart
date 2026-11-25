/// Model terstruktur untuk data 9 Candi Tanah Jawa pada tampilan Jelajah 3D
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
  });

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
      'https://oxfzvwebbbemmvrmmuxj.supabase.co/storage/v1/object/public/3d_models/prambanan.glb';

  /// Daftar lengkap 9 Candi Tanah Jawa
  /// Catatan: Saat ini baru Candi Borobudur yang memiliki model GLB aktif di Supabase.
  /// 8 candi lainnya menggunakan placeholder interaktif yang elegan.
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
      description: 'Punden berundak Mahayana terbesar di dunia. Struktur kosmologi Kamadhatu, Rupadhatu, hingga...',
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
      description: 'Memiliki tiga arca Buddha berukuran besar (Buddha Cakyamuni/Wairocana, Bodhisattva Avalokitesvara, dan Maitreya), relief ajaran Buddha/Jataka, serta menjadi..',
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
      description: 'Candi Pawon dipercaya menjadi penghubung spiritual dalam poros Borobudur–Mendut–Pawon serta...',
    ),
    Candi3DItem(
      id: 'gedong_songo',
      orderNumber: '04',
      region: 'KABUPATEN SEMARANG',
      name: 'Gedong Songo',
      categoryEra: 'BUDDHA • ABAD VII',
      imageUrl: 'assets/images/3d_thumbs/gedong_songo.png',
      modelUrl: gedongGlbUrl,
      hasRealGlb: true,
      description: 'Berasal dari bahasa Jawa gedong (bangunan) dan songo (sembilan), yang merujuk pada sembilan kelompok...',
    ),
    Candi3DItem(
      id: 'plaosan',
      orderNumber: '05',
      region: 'KLATEN',
      name: 'Plaosan',
      categoryEra: 'BUDDHA • ABAD VII',
      imageUrl: 'assets/images/3d_thumbs/plaosan.png',
      modelUrl: plaosanGlbUrl,
      hasRealGlb: true,
      description: 'Bagian yang lebih besar dan terawat, kerap disebut "Candi Kembar" karena memiliki dua candi induk yang berderet...',
    ),
    Candi3DItem(
      id: 'sewu',
      orderNumber: '06',
      region: 'KLATEN',
      name: 'Sewu',
      categoryEra: 'Buddha · Abad VIII',
      imageUrl: 'assets/images/3d_thumbs/sewu.png',
      modelUrl: sewuGlbUrl,
      hasRealGlb: true,
      description: 'Kata sewu berarti "seribu" dalam bahasa Jawa, yang lekat dengan kisah legenda Roro Jonggrang dan Bandung...',
    ),
    Candi3DItem(
      id: 'sukuh',
      orderNumber: '07',
      region: 'KARANGANYAR',
      name: 'Sukuh',
      categoryEra: 'Hindu · Abad XV',
      imageUrl: 'assets/images/3d_thumbs/sukuh.png',
      modelUrl: sukuhGlbUrl,
      hasRealGlb: true,
      description: 'Terdiri atas tiga teras berundak yang menghadap ke barat, dengan bangunan utama berbentuk trapesium yang sering...',
    ),
    Candi3DItem(
      id: 'cetho',
      orderNumber: '08',
      region: 'KARANGANYAR',
      name: 'Cetho',
      categoryEra: 'Hindu · Abad XV',
      imageUrl: 'assets/images/3d_thumbs/cetho.png',
      modelUrl: cethoGlbUrl,
      hasRealGlb: true,
      description: 'Dipercaya berfungsi sebagai tempat ruwatan (penyucian diri/pelepasan malapetaka atau kutukan) dan pemujaan...',
    ),
    Candi3DItem(
      id: 'prambanan',
      orderNumber: '09',
      region: 'KLATEN',
      name: 'Prambanan',
      categoryEra: 'Hindu · Abad IX',
      imageUrl: 'assets/images/3d_thumbs/prambanan.png',
      modelUrl: prambananGlbUrl,
      hasRealGlb: true,
      description: 'Didirikan pada masa Kerajaan Mataram Kuno (Wangsa Sanjaya), yang dikaitkan dengan Raja Rakai Pikatan..',
    ),
  ];
}
