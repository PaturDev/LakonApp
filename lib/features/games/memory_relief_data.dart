/// Data pasangan kartu untuk mini-game Memory Relief & Artefak.
class MemoryCardItem {
  final String id;
  final String title;
  final String origin;
  final String imageAsset;
  final String trivia;

  const MemoryCardItem({
    required this.id,
    required this.title,
    required this.origin,
    required this.imageAsset,
    required this.trivia,
  });
}

class MemoryDeck {
  final String id;
  final String title;
  final String subtitle;
  final String previewAsset;
  final int durationSeconds;
  final int maxRewardXp;
  final int gridColumns;
  final List<MemoryCardItem> pairs;

  const MemoryDeck({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.previewAsset,
    required this.durationSeconds,
    required this.maxRewardXp,
    required this.gridColumns,
    required this.pairs,
  });

  static const List<MemoryDeck> decks = [
    MemoryDeck(
      id: 'lanskap_candi',
      title: 'Lanskap 8 Candi',
      subtitle: '8 Pasangan · Cocokkan potret lapangan candi Jawa Tengah',
      previewAsset: 'assets/images/home/prambananbg.jpeg',
      durationSeconds: 95,
      maxRewardXp: 35,
      gridColumns: 4,
      pairs: [
        MemoryCardItem(
          id: 'borobudur_bg',
          title: 'Borobudur',
          origin: 'Magelang',
          imageAsset: 'assets/images/home/borobudurbg.jpeg',
          trivia:
              'Stupa Buddha terbesar di dunia dengan sepuluh tingkat Kamadhatu hingga Arupadhatu.',
        ),
        MemoryCardItem(
          id: 'prambanan_bg',
          title: 'Prambanan',
          origin: 'Sleman–Klaten',
          imageAsset: 'assets/images/home/prambananbg.jpeg',
          trivia:
              'Kompleks candi Hindu Trimurti dengan menara Candi Siwa menjulang 47 meter.',
        ),
        MemoryCardItem(
          id: 'mendut_bg',
          title: 'Mendut',
          origin: 'Magelang',
          imageAsset: 'assets/images/home/mendutbg.jpeg',
          trivia:
              'Berdiri satu poros suci dengan Candi Pawon menuju gerbang timur Borobudur.',
        ),
        MemoryCardItem(
          id: 'pawon_bg',
          title: 'Pawon',
          origin: 'Magelang',
          imageAsset: 'assets/images/home/pawonbg.jpeg',
          trivia:
              'Tempat penyucian sebelum umat menuju Candi Borobudur yang terletak 1,75 km di barat.',
        ),
        MemoryCardItem(
          id: 'gedong_bg',
          title: 'Gedong Songo',
          origin: 'Kab. Semarang',
          imageAsset: 'assets/images/home/gedongbg.jpeg',
          trivia:
              'Gugusan candi Hindu Syiwa di lereng sejuk Gunung Ungaran lebih dari 1.200 mdpl.',
        ),
        MemoryCardItem(
          id: 'plaosan_bg',
          title: 'Plaosan',
          origin: 'Klaten',
          imageAsset: 'assets/images/home/plaosanbg.jpeg',
          trivia:
              'Dikelilingi puluhan candi perwara dan stupa kecil di dataran Prambanan.',
        ),
        MemoryCardItem(
          id: 'sewu_bg',
          title: 'Sewu',
          origin: 'Klaten',
          imageAsset: 'assets/images/home/sewubg.jpeg',
          trivia:
              'Kompleks Manjusrigrha yang dijaga empat pasang arca raksasa Dwarapala.',
        ),
        MemoryCardItem(
          id: 'sukuh_bg',
          title: 'Sukuh',
          origin: 'Karanganyar',
          imageAsset: 'assets/images/home/sukuhbg.jpeg',
          trivia:
              'Piramida terpotong peninggalan akhir era Majapahit di lereng barat Gunung Lawu.',
        ),
      ],
    ),
    MemoryDeck(
      id: 'siluet_3d',
      title: 'Model 3D Nusantara',
      subtitle: '8 Pasangan · Kenali wujud arsitektur 3D dari dekat',
      previewAsset: 'assets/images/3d_thumbs/borobudur.png',
      durationSeconds: 95,
      maxRewardXp: 40,
      gridColumns: 4,
      pairs: [
        MemoryCardItem(
          id: 'borobudur_3d',
          title: '3D Borobudur',
          origin: 'Syailendra',
          imageAsset: 'assets/images/3d_thumbs/borobudur.png',
          trivia:
              'Denah berundak mandala simetris dengan mahkota stupa induk di puncak tengah.',
        ),
        MemoryCardItem(
          id: 'prambanan_3d',
          title: '3D Prambanan',
          origin: 'Medang',
          imageAsset: 'assets/images/3d_thumbs/prambanan.png',
          trivia:
              'Menara ramping bermahkota ratna menandai arsitektur klasik Jawa Tengah abad ke-9.',
        ),
        MemoryCardItem(
          id: 'mendut_3d',
          title: '3D Mendut',
          origin: 'Syailendra',
          imageAsset: 'assets/images/3d_thumbs/mendut.png',
          trivia:
              'Memiliki batur tinggi dengan tangga masuk di sisi barat laut menuju bilik utama.',
        ),
        MemoryCardItem(
          id: 'pawon_3d',
          title: '3D Pawon',
          origin: 'Syailendra',
          imageAsset: 'assets/images/3d_thumbs/pawon.png',
          trivia:
              'Tubuh candi ramping persegi dengan atap bertingkat dan mahkota stupa.',
        ),
        MemoryCardItem(
          id: 'gedong_3d',
          title: '3D Gedong Songo',
          origin: 'Mataram Kuno',
          imageAsset: 'assets/images/3d_thumbs/gedong_songo.png',
          trivia:
              'Kelompok candi berukuran mungil yang menyebar mengikuti kontur bukit.',
        ),
        MemoryCardItem(
          id: 'plaosan_3d',
          title: '3D Plaosan',
          origin: 'Rakai Pikatan',
          imageAsset: 'assets/images/3d_thumbs/plaosan.png',
          trivia:
              'Struktur bertingkat dua yang menggabungkan denah candi Hindu dan atap stupa.',
        ),
        MemoryCardItem(
          id: 'sewu_3d',
          title: '3D Sewu',
          origin: 'Panangkaran',
          imageAsset: 'assets/images/3d_thumbs/sewu.png',
          trivia:
              'Candi induk besar berpola salib Yunani dikelilingi empat baris perwara.',
        ),
        MemoryCardItem(
          id: 'cetho_3d',
          title: '3D Cetho',
          origin: 'Akhir Majapahit',
          imageAsset: 'assets/images/3d_thumbs/cetho.png',
          trivia:
              'Teras punden berundak berorientasi timur-barat dengan gapura bentar khas.',
        ),
      ],
    ),
  ];

  static MemoryDeck byId(String id) {
    return decks.firstWhere(
      (deck) => deck.id == id,
      orElse: () => decks.first,
    );
  }
}
