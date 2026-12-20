class CandiPuzzleLevel {
  final String id;
  final String name;
  final String region;
  final String era;
  final String photoAsset;
  final String thumbAsset;
  final String funFact;

  const CandiPuzzleLevel({
    required this.id,
    required this.name,
    required this.region,
    required this.era,
    required this.photoAsset,
    required this.thumbAsset,
    required this.funFact,
  });

  static const List<CandiPuzzleLevel> levels = [
    CandiPuzzleLevel(
      id: 'borobudur',
      name: 'Candi Borobudur',
      region: 'Magelang, Jawa Tengah',
      era: 'Abad ke-8–9 · Dinasti Syailendra',
      photoAsset: 'assets/images/home/borobudurbg.jpeg',
      thumbAsset: 'assets/images/3d_thumbs/borobudur.png',
      funFact:
          'Borobudur tersusun dari sekitar 2 juta balok batu andesit yang saling mengunci tanpa adukan semen.',
    ),
    CandiPuzzleLevel(
      id: 'prambanan',
      name: 'Candi Prambanan',
      region: 'Sleman–Klaten, DI Yogyakarta',
      era: 'Abad ke-9 · Kerajaan Medang',
      photoAsset: 'assets/images/home/prambananbg.jpeg',
      thumbAsset: 'assets/images/3d_thumbs/prambanan.png',
      funFact:
          'Menara utama Candi Siwa di kompleks Prambanan menjulang setinggi 47 meter sebagai candi Hindu tertinggi di Indonesia.',
    ),
    CandiPuzzleLevel(
      id: 'mendut',
      name: 'Candi Mendut',
      region: 'Magelang, Jawa Tengah',
      era: 'Abad ke-9 · Dinasti Syailendra',
      photoAsset: 'assets/images/home/mendutbg.jpeg',
      thumbAsset: 'assets/images/3d_thumbs/mendut.png',
      funFact:
          'Candi Mendut berada pada satu garis lurus suci bersama Candi Pawon dan Candi Borobudur.',
    ),
    CandiPuzzleLevel(
      id: 'pawon',
      name: 'Candi Pawon',
      region: 'Magelang, Jawa Tengah',
      era: 'Abad ke-9 · Dinasti Syailendra',
      photoAsset: 'assets/images/home/pawonbg.jpeg',
      thumbAsset: 'assets/images/3d_thumbs/pawon.png',
      funFact:
          'Meskipun berukuran mungil, Candi Pawon terkenal dengan ukiran Pohon Kalpataru dan pundi-pundi kemakmuran.',
    ),
    CandiPuzzleLevel(
      id: 'gedong_songo',
      name: 'Candi Gedong Songo',
      region: 'Kab. Semarang, Jawa Tengah',
      era: 'Abad ke-8–9 · Mataram Kuno',
      photoAsset: 'assets/images/home/gedongbg.jpeg',
      thumbAsset: 'assets/images/3d_thumbs/gedong_songo.png',
      funFact:
          'Gugusan candi Hindu ini dibangun di lereng Gunung Ungaran pada ketinggian lebih dari 1.200 mdpl.',
    ),
    CandiPuzzleLevel(
      id: 'plaosan',
      name: 'Candi Plaosan',
      region: 'Klaten, Jawa Tengah',
      era: 'Abad ke-9 · Rakai Pikatan',
      photoAsset: 'assets/images/home/plaosanbg.jpeg',
      thumbAsset: 'assets/images/3d_thumbs/plaosan.png',
      funFact:
          'Candi kembar Plaosan Lor memadukan corak arsitektur Buddha dan Hindu sebagai simbol persatuan dua wangsa.',
    ),
    CandiPuzzleLevel(
      id: 'sewu',
      name: 'Candi Sewu',
      region: 'Klaten, Jawa Tengah',
      era: 'Abad ke-8 · Rakai Panangkaran',
      photoAsset: 'assets/images/home/sewubg.jpeg',
      thumbAsset: 'assets/images/3d_thumbs/sewu.png',
      funFact:
          'Candi Sewu sejatinya terdiri dari 249 candi dalam kompleks Manjusrigrha dan dijaga empat pasang arca Dwarapala raksasa.',
    ),
    CandiPuzzleLevel(
      id: 'sukuh',
      name: 'Candi Sukuh',
      region: 'Karanganyar, Jawa Tengah',
      era: 'Abad ke-15 · Akhir Majapahit',
      photoAsset: 'assets/images/home/sukuhbg.jpeg',
      thumbAsset: 'assets/images/3d_thumbs/sukuh.png',
      funFact:
          'Profil piramida terpotong Candi Sukuh di lereng Gunung Lawu membedakannya dari candi klasik Jawa Tengah.',
    ),
    CandiPuzzleLevel(
      id: 'cetho',
      name: 'Candi Cetho',
      region: 'Karanganyar, Jawa Tengah',
      era: 'Abad ke-15 · Akhir Majapahit',
      photoAsset: 'assets/images/home/cethobg.jpeg',
      thumbAsset: 'assets/images/3d_thumbs/cetho.png',
      funFact:
          'Berdiri hampir 1.500 mdpl, pelataran berundak Candi Cetho kerap diselimuti kabut pegunungan Lawu.',
    ),
  ];

  static CandiPuzzleLevel dailyCandiPuzzle([DateTime? now]) {
    final target = now ?? DateTime.now();
    final daySeed = target.year * 1000 +
        target.difference(DateTime(target.year, 1, 1)).inDays;
    return levels[daySeed % levels.length];
  }

  static CandiPuzzleLevel byId(String id) {
    return levels.firstWhere(
      (level) => level.id == id,
      orElse: () => levels.first,
    );
  }
}
