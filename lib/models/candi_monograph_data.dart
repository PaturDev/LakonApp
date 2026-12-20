enum MonographType { sejarah, budaya }

class SpecMiniBox {
  final String label;
  final String value;
  final String sublabel;
  final bool accentRose;

  const SpecMiniBox({
    required this.label,
    required this.value,
    required this.sublabel,
    this.accentRose = false,
  });
}

class DynastyInfoCard {
  final String label;
  final String title;
  final String body;
  final String? badge;
  final String iconType; // 'etymology', 'founder', 'architect', 'epigraphy'
  final String? diagramImageAsset;
  final String? embeddedQuoteLabel;
  final String? embeddedQuoteText;
  final List<SpecMiniBox> specBoxes;
  final bool italicTitle;

  const DynastyInfoCard({
    required this.label,
    required this.title,
    required this.body,
    this.badge,
    this.iconType = 'etymology',
    this.diagramImageAsset,
    this.embeddedQuoteLabel,
    this.embeddedQuoteText,
    this.specBoxes = const [],
    this.italicTitle = false,
  });
}

class ChronicleEvent {
  final String year;
  final String tag;
  final String title;
  final String description;
  final bool isHighlight;
  final bool isAlert;

  const ChronicleEvent({
    required this.year,
    required this.tag,
    required this.title,
    required this.description,
    this.isHighlight = false,
    this.isAlert = false,
  });
}

class EpigraphyProof {
  final String title;
  final String yearBadge;
  final String quoteLabel;
  final String quoteText;
  final String translationText;
  final String? extraNoteTitle;
  final String? extraNoteBody;

  const EpigraphyProof({
    required this.title,
    required this.yearBadge,
    required this.quoteLabel,
    required this.quoteText,
    required this.translationText,
    this.extraNoteTitle,
    this.extraNoteBody,
  });
}

class SejarahSubItem {
  final String? title;
  final String? rightBadge;
  final String body;
  final String iconType; // 'tree', 'drop', 'check', 'flask', 'tools', 'lotus', 'bolt', 'book', 'steam', 'none'
  final bool accentRose;

  const SejarahSubItem({
    this.title,
    this.rightBadge,
    required this.body,
    this.iconType = 'check',
    this.accentRose = false,
  });
}

class SejarahYearEntry {
  final String year;
  final String title;
  final String body;

  const SejarahYearEntry({
    required this.year,
    required this.title,
    required this.body,
  });
}

class SejarahZoneRow {
  final int number;
  final String title;
  final String rightLabel;

  const SejarahZoneRow({
    required this.number,
    required this.title,
    required this.rightLabel,
  });
}

abstract class SejarahBlock {
  const SejarahBlock();
}

class SejarahHeaderBlock extends SejarahBlock {
  final String? eyebrow;
  final String title;
  final String? trailing;
  final bool trailingPillRose;
  final bool useDot;
  final bool useIcon;

  const SejarahHeaderBlock({
    this.eyebrow,
    required this.title,
    this.trailing,
    this.trailingPillRose = false,
    this.useDot = false,
    this.useIcon = false,
  });
}

class SejarahRichCardBlock extends SejarahBlock {
  final String? label;
  final String? title;
  final String? subtitle;
  final String? badge;
  final String? rightYear;
  final String? circleBadge;
  final bool circleGold;
  final bool badgeRose;
  final String? iconType;
  final String? imageAsset;
  final String? body;
  final String? quoteLabel;
  final String? quoteBadge;
  final String? quoteText;
  final String? quoteBody;
  final List<SejarahSubItem> subItems;
  final List<SpecMiniBox> specBoxes;
  final List<CosmologyStatBox> statBar;
  final List<String> footerRow;
  final String? afterBody;
  final bool transparentContainer;

  const SejarahRichCardBlock({
    this.label,
    this.title,
    this.subtitle,
    this.badge,
    this.rightYear,
    this.circleBadge,
    this.circleGold = false,
    this.badgeRose = false,
    this.iconType,
    this.imageAsset,
    this.body,
    this.quoteLabel,
    this.quoteBadge,
    this.quoteText,
    this.quoteBody,
    this.subItems = const [],
    this.specBoxes = const [],
    this.statBar = const [],
    this.footerRow = const [],
    this.afterBody,
    this.transparentContainer = false,
  });
}

class SejarahTwoColumnsCardBlock extends SejarahBlock {
  final String leftIcon;
  final String leftTitle;
  final String leftBody;
  final String leftFooter;
  final String rightIcon;
  final String rightTitle;
  final String rightBody;
  final String rightFooter;

  const SejarahTwoColumnsCardBlock({
    required this.leftIcon,
    required this.leftTitle,
    required this.leftBody,
    required this.leftFooter,
    required this.rightIcon,
    required this.rightTitle,
    required this.rightBody,
    required this.rightFooter,
  });
}

class SejarahEditorialBlock extends SejarahBlock {
  final String? eyebrow;
  final String? title;
  final String? body;
  final String? calloutBox;
  final String? footerCaps;

  const SejarahEditorialBlock({
    this.eyebrow,
    this.title,
    this.body,
    this.calloutBox,
    this.footerCaps,
  });
}

class SejarahAzimuthCardBlock extends SejarahBlock {
  final String azimuthLabel;
  final String badge;
  final String title;
  final String body;

  const SejarahAzimuthCardBlock({
    required this.azimuthLabel,
    required this.badge,
    required this.title,
    required this.body,
  });
}

class SejarahYearListCardBlock extends SejarahBlock {
  final String headerLabel;
  final List<SejarahYearEntry> entries;

  const SejarahYearListCardBlock({
    required this.headerLabel,
    required this.entries,
  });
}

class SejarahTopStatsRowBlock extends SejarahBlock {
  final List<SpecMiniBox> items;

  const SejarahTopStatsRowBlock({required this.items});
}

class SejarahZoneCardBlock extends SejarahBlock {
  final String title;
  final String subtitle;
  final List<SejarahZoneRow> rows;

  const SejarahZoneCardBlock({
    required this.title,
    required this.subtitle,
    required this.rows,
  });
}

class SejarahTimelineBlock extends SejarahBlock {
  final List<ChronicleEvent> events;

  const SejarahTimelineBlock({required this.events});
}

class SejarahContent {
  final String? dynastyTitle;
  final String? dynastySubtitle;
  final String? headlineTitle;
  final List<DynastyInfoCard> dynastyCards;
  final String? chronicleHeaderLabel;
  final String? chronicleHeaderTitle;
  final String? chronicleRange;
  final bool useCompactTimeline;
  final List<ChronicleEvent> timelineEvents;
  final String? epigraphySubtitle;
  final EpigraphyProof? epigraphy;
  final List<SejarahBlock> customBlocks;

  const SejarahContent({
    this.dynastyTitle = 'PONDASI DINASTI',
    this.dynastySubtitle,
    this.headlineTitle,
    this.dynastyCards = const [],
    this.chronicleHeaderLabel,
    this.chronicleHeaderTitle,
    this.chronicleRange,
    this.useCompactTimeline = false,
    this.timelineEvents = const [],
    this.epigraphySubtitle,
    this.epigraphy,
    this.customBlocks = const [],
  });
}

class CosmologyStatBox {
  final String value;
  final String label;

  const CosmologyStatBox({
    required this.value,
    required this.label,
  });
}

class CosmologyLayerCard {
  final int levelNumber;
  final String badge;
  final String terraceLabel;
  final String title;
  final String subtitle;
  final String description;
  final List<CosmologyStatBox> statBoxes;
  final List<String> chips;
  final List<String> footerNotes;

  const CosmologyLayerCard({
    required this.levelNumber,
    required this.badge,
    required this.terraceLabel,
    required this.title,
    required this.subtitle,
    required this.description,
    this.statBoxes = const [],
    this.chips = const [],
    this.footerNotes = const [],
  });
}

class BudayaContent {
  final String sectionTitle;
  final String sectionSubtitle;
  final List<CosmologyLayerCard> layers;
  final List<SejarahBlock> customBlocks;

  const BudayaContent({
    this.sectionTitle = '',
    this.sectionSubtitle = '',
    this.layers = const [],
    this.customBlocks = const [],
  });
}

class CandiMonograph {
  final String id;
  final int orderIndex;
  final String name;
  final String shortName;
  final String subtitle;
  final String highlightBadge;
  final String heritageBadge;
  final String villageLocation;
  final String regionLocation;
  final String heroLocationLine;
  final String yearRange;
  final String imageAsset;
  final SejarahContent sejarah;
  final BudayaContent budaya;

  const CandiMonograph({
    required this.id,
    required this.orderIndex,
    required this.name,
    required this.shortName,
    required this.subtitle,
    required this.highlightBadge,
    required this.heritageBadge,
    required this.villageLocation,
    required this.regionLocation,
    required this.heroLocationLine,
    required this.yearRange,
    required this.imageAsset,
    required this.sejarah,
    required this.budaya,
  });

  String get romanIndex {
    const numerals = [
      'I',
      'II',
      'III',
      'IV',
      'V',
      'VI',
      'VII',
      'VIII',
      'IX',
    ];
    if (orderIndex >= 1 && orderIndex <= numerals.length) {
      return 'CANDI ${numerals[orderIndex - 1]}';
    }
    return 'CANDI $orderIndex';
  }

  static CandiMonograph byId(String id) {
    return list.firstWhere(
      (c) => c.id == id,
      orElse: () => list.first,
    );
  }

  static const List<CandiMonograph> list = [
    // =========================================================================
    // 1. BOROBUDUR
    // =========================================================================
    CandiMonograph(
      id: 'borobudur',
      orderIndex: 1,
      name: 'Candi Borobudur',
      shortName: 'Borobudur',
      subtitle: 'Kamulan Bhumisambhara Budhara',
      highlightBadge: 'Candi Buddha Mahayana terbesar di dunia',
      heritageBadge: 'UNESCO #592',
      villageLocation: 'Desa Borobudur',
      regionLocation: 'Magelang, Jawa Tengah',
      heroLocationLine: 'Lembah Progo, Magelang · ~770 – 825 M',
      yearRange: '780–840 M',
      imageAsset: 'assets/images/home/borobudurbg.jpeg',
      sejarah: SejarahContent(
        dynastyTitle: 'PONDASI DINASTI',
        dynastySubtitle: 'Mataram Kuno',
        dynastyCards: [
          DynastyInfoCard(
            iconType: 'etymology',
            label: 'ETIMOLOGI EPIGRAFIS',
            title: 'Sambharabudhara',
            body:
                'Berakar dari bahasa Sansekerta yang bermakna "Gunung Himpunan Kebajikan Sepuluh Tingkatan Bodhisattva". Pergeseran fonetis ratusan tahun menyederhanakannya menjadi Borobudur.',
          ),
          DynastyInfoCard(
            iconType: 'founder',
            label: 'Inisiator Monumen Suci',
            title: 'Raja Samaratungga & Putri Pramodhawardhani',
            body:
                'Di bawah naungan trah Buddha Mahayana Wangsa Syailendra, proyek monumental ini dibangun sebagai manifestasi persembahan spiritual agung yang menyatukan seluruh sumber daya lembah subur Kedu.',
          ),
          DynastyInfoCard(
            iconType: 'architect',
            label: 'Sang Arsitek Legendaris',
            title: 'Sang Gunadharma',
            badge: '2 JUTA BLOK BATU',
            body:
                'Merancang punden berundak tanpa secuil pun mortar perekat. Memanfaatkan sistem kuncian batu Interlocking Dovetail Joint (ekor burung) dan purus-lubang berbahan andesit vulkanik tahan gempa selama lebih dari 12 abad.',
            diagramImageAsset: 'assets/images/dovetail_joint.png',
          ),
        ],
        chronicleRange: '770 M – 1983 M',
        timelineEvents: [
          ChronicleEvent(
            year: '770 Masehi',
            tag: 'Era Dharanindra',
            title: 'Peletakan Fondasi Pertama',
            description:
                'Rakai Panangkaran dan Dharanindra memulai pengurukan bukit alami sebagai inti massa candi, meratakan lereng untuk punden terasering suci.',
          ),
          ChronicleEvent(
            year: '825 Masehi',
            tag: 'Puncak Kejayaan',
            title: 'Penyelesaian Mahakarya 10 Tingkat',
            description:
                'Raja Samaratungga meresmikan kompleks piramida berundak 10 teras konsentris yang melambangkan 10 tingkatan Dasabodhisattwabhumika.',
            isHighlight: true,
          ),
          ChronicleEvent(
            year: 'Abad 10 – 11 Masehi',
            tag: 'Eksodus Mataram',
            title: 'Letusan Dahsyat Merapi & Hibernasi Abadi',
            description:
                'Erupsi vulkanik menimbun kawasan Kedu. Mpu Sindok memindahkan pusat kekuasaan ke lembah Brantas Jawa Timur, membiarkan Borobudur tertidur di balik belantara dan abu vulkanis selama berabad-abad.',
            isAlert: true,
          ),
          ChronicleEvent(
            year: '1814 Masehi',
            tag: 'Ekspedisi Cornelius',
            title: 'Penemuan Kembali dari Balik Semak Belukar',
            description:
                'Gubernur Jenderal Sir Thomas Stamford Raffles mengutus insinyur H.C. Cornelius setelah mendengar petunjuk lisan penduduk desa setempat mengenai "gunung candi terkubur".',
          ),
          ChronicleEvent(
            year: '1907 – 1911 M',
            tag: 'Era Van Erp',
            title: 'Restorasi Saintifik Pertama',
            description:
                'Theodor van Erp memimpin rekonstruksi total teras bundar Arupadhatu dan memasang kembali susunan stupa utama dengan metodologi arkeologi modern awal.',
          ),
          ChronicleEvent(
            year: '1973 – 1983 M',
            tag: 'UNESCO Grand Restoration',
            title: 'Anastilosis Total Skala Dunia',
            description:
                'Bongkar pasang akbar lebih dari sejuta balok batu dipimpin Pemerintah RI dan UNESCO guna memasang drainase beton berteknologi kedap air serta menyelamatkan relief dari jamur pelapukan.',
          ),
        ],
        epigraphySubtitle: 'Prasasti Otentik',
        epigraphy: EpigraphyProof(
          title: 'Prasasti Kayumwungan (Karangtengah)',
          yearBadge: 'Tahun 824 M',
          quoteLabel: 'BAIT SANSEKERTA (AKSARA JAWA KUNO / KAWI)',
          quoteText:
              '"...śrīmatīm rājyasampadam, bhūmisambhārabudhāre vihitām..."',
          translationText:
              'Terjemahan Kurasi: Menegaskan bahwa Sri Maharaja Samaratungga meresmikan sebuah bangunan suci pemujaan Buddha bernama Bhumisambhara guna melimpahkan kemakmuran dan perlindungan rohani bagi seluruh semesta kerajaan.',
          extraNoteTitle: 'Prasasti Tri Tepusan (842 M)',
          extraNoteBody:
              'Menyebutkan status tanah sima bebas pajak yang dianugerahkan Putri Sri Pramodhawardhani khusus bagi pemeliharaan abadi kompleks suci Kamulan Bhumisambhara.',
        ),
      ),
      budaya: BudayaContent(
        sectionTitle: 'STRUKTUR KOSMOLOGIS',
        sectionSubtitle: 'Konsep Tridhatu',
        layers: [
          CosmologyLayerCard(
            levelNumber: 3,
            badge: 'PUNCAK NIRWANA',
            terraceLabel: 'Teras 8, 9, 10',
            title: 'Arupadhatu',
            subtitle: 'Alam Tanpa Rupa & Pelepasan Mutlak',
            description:
                'Tiga teras melingkar konsentris tanpa relief narasi duniawi. Dihuni ==72 stupa terawang== berongga belah ketupat dan bujur sangkar yang membungkus arca Dhyani Buddha, mengitari Stupa Induk raksasa yang tertutup hampa sempurna—simbol moksa dan kekosongan hakiki (Sunyata).',
            statBoxes: [
              CosmologyStatBox(value: '72 Stupa', label: 'Teras Melingkar'),
              CosmologyStatBox(value: '0 Relief', label: 'Hampa / Non-Rupa'),
            ],
          ),
          CosmologyLayerCard(
            levelNumber: 2,
            badge: 'ALAM BERWUJUD',
            terraceLabel: 'Teras 3, 4, 5, 6, 7',
            title: 'Rupadhatu',
            subtitle: 'Alam Rupa Namun Lepas dari Nafsu Liar',
            description:
                'Lima teras bujur sangkar berlorong sempit dengan dinding kaya pahatan narasi: epik **Lalitavistara** (kelahiran Sidharta), kisah teladan kemurahan hati **Jataka & Jatakamala**, serta pencarian hakikat pencerahan spiritual pemuda Sudhana dalam **Gandavyuha**.',
            chips: [
              '1.300 Panel Naratif',
              '1.212 Panel Dekoratif',
              '432 Relung Arca',
            ],
          ),
          CosmologyLayerCard(
            levelNumber: 1,
            badge: 'KAKI TERSEMBUNYI',
            terraceLabel: 'Teras 1 & 2 (Dasar)',
            title: 'Kamadhatu',
            subtitle: 'Alam Hasrat, Hawa Nafsu, & Hukum Karma',
            description:
                'Bagian kaki asli yang ditutup oleh selasar penyangga batu tambahan (undak encasement) demi kestabilan struktural. Mengandung relief **Maha Karmawibhangga** yang memotret realitas hukum sebab-akibat, perbuatan tercela, dan ganjaran neraka-surga duniawi.',
            footerNotes: [
              '160 Panel Terkubur',
              '4 Panel Terbuka di Sudut Tenggara',
            ],
          ),
        ],
      ),
    ),

    // =========================================================================
    // 2. MENDUT
    // =========================================================================
    CandiMonograph(
      id: 'mendut',
      orderIndex: 2,
      name: 'Candi Mendut',
      shortName: 'Mendut',
      subtitle: 'Venuvana — Kuil Hutan Bambu',
      highlightBadge: 'Poros Suci Waisak',
      heritageBadge: '824 M',
      villageLocation: 'Desa Mendut',
      regionLocation: 'Magelang, Jawa Tengah',
      heroLocationLine: 'Jalan Mayor Kusen, Desa Mendut · ~ 854 M - 1904',
      yearRange: '824 M',
      imageAsset: 'assets/images/home/mendutbg.jpeg',
      sejarah: SejarahContent(
        dynastyTitle: null,
        dynastyCards: [
          DynastyInfoCard(
            iconType: 'epigraphy',
            label: 'GENEALOGI & EPIGRAFI',
            title: 'Prakarsa Wangsa Syailendra',
            body:
                'Monumen suci ini didirikan di bawah titah Raja Indra (bergelar Sri Maharaja Rakai Panunggalan), raja ketiga dari dinasti maritim agung Syailendra yang menganut mazhab Buddha Mahayana Tantrayana.',
            embeddedQuoteLabel: 'PRASASTI KARANGTENGAH (824 M)',
            embeddedQuoteText:
                '"Śrī Mahārāja bapa ning Samaratunga manangun wihāra i Venuvana..." — Menyatakan Samaratungga mempersembahkan suaka wihara di Venuvana (hutan rumpun bambu), tempat para biksu menimba hening sebelum berziarah menuju gunung mandala Borobudur.',
            specBoxes: [
              SpecMiniBox(
                label: 'Orientasi Bilik',
                value: 'Barat Daya (264°)',
                sublabel: 'Menghadap Benares, India',
              ),
              SpecMiniBox(
                label: 'Tinggi Bangunan',
                value: '26,4 Meter',
                sublabel: 'Batur Masif Berundak',
                accentRose: true,
              ),
            ],
          ),
        ],
        chronicleHeaderLabel: 'REKAM JEJAK KONSERVASI',
        chronicleHeaderTitle: 'Kronologi Kebangkitan Candi',
        useCompactTimeline: true,
        timelineEvents: [
          ChronicleEvent(
            year: '824 Masehi',
            tag: 'Pentahbisan Awal',
            title: 'Pentahbisan Awal',
            description:
                'Selesai dibangun dan diresmikan oleh Sri Maharaja Rakai Panunggalan untuk mempererat relasi spiritual antara Wangsa Sanjaya dan Syailendra.',
          ),
          ChronicleEvent(
            year: '1836 Masehi',
            tag: 'Penemuan Kembali',
            title: 'Penemuan Kembali',
            description:
                'Ditemukan kembali dalam keadaan terkubur reruntuhan lahar Gunung Merapi dan semak belukar liar oleh Residen Kedu masa kolonial Belanda, C.L. Hartmann.',
            isAlert: true,
          ),
          ChronicleEvent(
            year: '1897 – 1904 Masehi',
            tag: 'Restorasi Ilmiah',
            title: 'Restorasi Ilmiah',
            description:
                'Dr. J.L.A. Brandes memimpin pembersihan anastilosis. Dilanjutkan Theodoor van Erp yang berhasil merekonstruksi struktur atap stupa bertingkat tiga yang megah.',
          ),
        ],
      ),
      budaya: BudayaContent(
        customBlocks: [
          SejarahHeaderBlock(
            eyebrow: 'SANCTUM SANCTORUM',
            title: 'Trinitas Arca Bilik Utama',
            trailing: 'Monolit 3 Meter',
            trailingPillRose: true,
          ),
          SejarahRichCardBlock(
            imageAsset: 'assets/images/mendut_trinitas.png',
            body:
                'Berbeda dari candi Jawa kuno pada umumnya yang berarca lepas atau hilang, ketiga arca andesit raksasa di Garbhagrha Mendut masih **bersemayam utuh pada posisi aslinya sejak abad ke-9** tanpa pernah dipindahkan.',
          ),
          SejarahRichCardBlock(
            iconType: 'lotus',
            title: '1. Dhyani Buddha Cakyamuni',
            badge: 'Pusat · 3.0 m',
            body:
                'Duduk dengan gaya santai *Pralambapadasana* (kaki menjuntai ke bawah seperti tradisi Yunani-Buddhisme Gandhara), tangan membentuk ==Dharmacakramudra==—simbol abadi pemutaran roda dharma pertama di Taman Rusa Isipatana.',
          ),
          SejarahRichCardBlock(
            iconType: 'drop',
            badgeRose: true,
            title: '2. Bodhisattva Avalokitesvara',
            badge: 'Sisi Kiri · 2.4 m',
            body:
                'Manifestasi welas asih tanpa batas (Karuna). Memegang tangkai teratai merah (*Padmapani*), dengan mahkota *jatamakuta* berhias miniatur figur Buddha Amitabha.',
          ),
          SejarahRichCardBlock(
            iconType: 'bolt',
            title: '3. Bodhisattva Vajrapani',
            badge: 'Sisi Kanan · 2.6 m',
            body:
                'Personifikasi kekuatan spiritual pelindung ajaran sang Buddha. Memegang gada petir intan (*Vajra*) bertumpu di atas paha kanannya yang bersila anggun.',
          ),
          SejarahRichCardBlock(
            iconType: 'paw',
            label: 'PAHATAN EDUKASI DINDING LUAR',
            title: 'Fabel Moral Tantri Kamandaka',
            body:
                'Sebelum memasuki keheningan bilik, peziarah disambut 31 panel relief fabel hewan di batur candi. Relief ini berfungsi sebagai kurikulum budi pekerti dasar rakyat jelata sebelum menaiki jenjang spiritual yang lebih tinggi ke Borobudur.',
            subItems: [
              SejarahSubItem(
                iconType: 'none',
                title: 'Kura-Kura & Sepasang Angsa',
                rightBadge: 'Pesan: Kendali Tutur Kata',
                body:
                    'Mengisahkan kura-kura yang diterbangkan dua ekor angsa menggunakan sebatang ranting kayu. Di udara, ia tergoda membalas cemoohan anjing di darat, membuka mulutnya, lalu jatuh dan celaka karena ketidakmampuan menahan ucapan.',
              ),
              SejarahSubItem(
                iconType: 'none',
                accentRose: true,
                title: 'Burung Gagak & Kera Cerdik',
                rightBadge: 'Pesan: Kebijaksanaan Akal',
                body:
                    'Alegori tentang tipu muslihat serigala yang berhasil digagalkan oleh kolaborasi kecerdikan kera dan ketajaman penglihatan burung gagak penjaga hutan bambu.',
              ),
            ],
          ),
        ],
      ),
    ),

    // =========================================================================
    // 3. PAWON
    // =========================================================================
    CandiMonograph(
      id: 'pawon',
      orderIndex: 3,
      name: 'Candi Pawon',
      shortName: 'Pawon',
      subtitle: 'Brajanalan — Api Penyucian Batin',
      highlightBadge: 'Candi Bajranalan',
      heritageBadge: 'mahluk mitologi Kinara Kinari',
      villageLocation: 'Dusun Brojonalan',
      regionLocation: 'Magelang, Jawa Tengah',
      heroLocationLine: 'Dusun Brojonalan, Desa Wanurejo · ~ 782 M - 1908',
      yearRange: '782–1908 M',
      imageAsset: 'assets/images/home/pawonbg.jpeg',
      sejarah: SejarahContent(
        customBlocks: [
          SejarahHeaderBlock(title: 'Asal-Usul & Tafsir Etimologis'),
          SejarahRichCardBlock(
            body:
                'Terletak bersahaja di tengah pemukiman warga Desa Brojonalan, monumen mungil berdinding andesit gelap ini menyimpan teka-teki nama yang memikat dua kubu besar sejarah Jawa Kuno. Dari dapur perabuan abu raja hingga altar api petir halilintar, Pawon adalah panggung peleburan simbolik.',
          ),
          SejarahRichCardBlock(
            iconType: 'dash',
            title: 'Tafsir I: "Per-awu-an"',
            badge: 'Hipotesis Belanda',
            badgeRose: true,
            body:
                'Arkeolog era kolonial seperti J.L.A. Brandes mengajukan hipotesis bahwa kata Pawon berakar dari kata Jawa "Awu" (abu), merujuk pada kata Per-awu-an atau tempat penaburan/penyimpanan abu jenazah bangsawan Sailendra, yang diasosiasikan dengan Raja Indra (ayahanda Samaratungga).',
          ),
          SejarahRichCardBlock(
            iconType: 'bolt',
            title: 'Tafsir II: "Vajra-Anala"',
            badge: 'Epigrafi Modern',
            body:
                'Kajian filologi terkini menghubungkan nama desa sekitar (Brojonalan) dengan akar kata Sansekerta: Vajra (halilintar/berlian kesucian) dan Anala (api suci penyucian). Pawon diyakini sebagai altar perapian sakral pembakaran dupa gaharu dalam upacara Tantra Buddhis untuk meluruhkan noda batin peziarah.',
          ),
          SejarahHeaderBlock(
            title: 'Poros Suci 115° Garis Lurus',
            trailing: 'TRILOGI KOSMIK',
          ),
          SejarahAzimuthCardBlock(
            azimuthLabel: 'AZIMUTH:  115.02°  E',
            badge: 'Tunggal Lurus',
            title: 'Pos Transit Pemurnian Pikiran',
            body:
                'Pawon bukan sekadar bangunan tambahan, melainkan titik tengah ritus pradaksina. Para peziarah mengawali perjalanan dari Candi Mendut untuk menerima petuah dharma, berhenti di bilik Pawon guna membakar dupa dan membersihkan pikiran dari kabut keduniawian, sebelum akhirnya menapaki undakan agung mandala Borobudur di bawah sinar bulan purnama Waisak.',
          ),
          SejarahHeaderBlock(title: 'Ikonografi & Relief Kalpataru'),
          SejarahRichCardBlock(
            imageAsset: 'assets/images/pawon_kalpataru.png',
            body:
                'Pada dinding luar bilik candi terpahat mahakarya ornamen klasik Sailendra: motif Pohon Hayat Kalpataru yang tumbuh subur menjulang di antara wadah kendi pusaka kemakmuran (Purna-ghata).',
            subItems: [
              SejarahSubItem(
                iconType: 'tree',
                title: 'Kinnara & Kinnari Kayangan',
                body:
                    'Sepasang makhluk mitologis berkepala manusia berbadan burung menatap dahan pohon sebagai lambang kesetiaan dan penjaga berkah suci surga Tushita.',
              ),
              SejarahSubItem(
                iconType: 'drop',
                accentRose: true,
                title: 'Purna-Ghata (Guci Permata)',
                body:
                    'Ornamen kendi bundar yang memancarkan kekayaan spiritual tak terhingga dan untaian mutiara di antara sulur flora andesit.',
              ),
            ],
          ),
          SejarahHeaderBlock(title: 'Konservasi & Keunikan Bilik'),
          SejarahRichCardBlock(
            iconType: 'air',
            title: 'Ventilasi Khusus Pengasapan',
            body:
                'Berbeda dengan candi tunggal Mataram Kuno lainnya, Pawon memiliki jendela ventilasi kecil dengan lubang berteralis batu pada dinding atas bilik. Fitur ini dirancang presisi untuk melepas kepekatan asap dupa pembakaran tanpa memadamkan bara dupa wangi di altar tengah.',
          ),
          SejarahRichCardBlock(
            iconType: 'epigraphy',
            badgeRose: true,
            title: 'Pemugaran Kolonial 1903',
            body:
                'Dipugar secara intensif oleh jawatan kepurbakalaan Belanda di bawah pimpinan Van Erp. Saat ditemukan terkubur lahar dingin Gunung Merapi dan semak belukar, relung bilik telah kosong tanpa arca utama, menyisakan lapik berhiaskan relief teratai ganda.',
          ),
        ],
      ),
      budaya: BudayaContent(
        customBlocks: [
          SejarahRichCardBlock(
            body:
                'Di antara Mendut dan Borobudur, Candi Pawon hadir sebagai persinggahan dalam lanskap suci Buddha. Bangunannya kecil, tetapi pahatan pada dindingnya menyimpan gagasan tentang kehidupan, kemakmuran, dan perjalanan spiritual.',
          ),
          SejarahEditorialBlock(
            eyebrow: 'POROS SUCI DI LEMBAH KEDU',
            title: 'Satu rangkaian perjalanan Waisak',
            body:
                'Mendut, Pawon, dan Borobudur berada dalam satu garis yang hampir lurus. Hingga kini, ketiganya menjadi bagian penting prosesi Waisak: perjalanan umat bergerak dari Mendut, singgah di Pawon, lalu menuju Borobudur.',
          ),
          SejarahEditorialBlock(
            title: 'Kalpataru & Kinara-Kinari',
            body:
                'Pada dinding luar, pohon kalpataru diapit sepasang kinara-kinari, makhluk kahyangan berwujud setengah manusia dan setengah burung. Pohon kehidupan ini berkaitan dengan harapan akan kesejahteraan dan kebajikan dalam dunia Buddha.',
            calloutBox:
                'Bacalah relief sebagai simbol keagamaan, bukan sekadar hiasan batu.',
          ),
          SejarahEditorialBlock(
            title: 'Ruang kecil, warisan besar',
            body:
                'Candi berbahan batu andesit ini memiliki satu bilik utama yang kini tidak menyimpan arca. Susunan kaki, tubuh, dan atapnya menunjukkan ketelitian arsitektur Jawa Tengah masa klasik. Pawon menjadi pengingat bahwa bangunan berskala kecil pun dapat memuat makna sakral yang kaya.',
            footerCaps: 'JEJAK BUDDHA · ABAD VIII–IX M',
          ),
        ],
      ),
    ),

    // =========================================================================
    // 4. GEDONG SONGO
    // =========================================================================
    CandiMonograph(
      id: 'gedong_songo',
      orderIndex: 4,
      name: 'Candi Gedong Songo',
      shortName: 'Gedong Songo',
      subtitle: 'Sembilan Gugusan Lereng Ungaran',
      highlightBadge: 'sembilan bangunan',
      heritageBadge: 'Kerajaan Mataram Kuno (Dinasti Sanjaya)',
      villageLocation: 'Bandungan',
      regionLocation: 'Kabupaten Semarang, Jawa Tengah',
      heroLocationLine: 'Lereng Gunung Ungaran, Kabupaten Semarang · 732 M',
      yearRange: '730–780 M',
      imageAsset: 'assets/images/home/gedongbg.jpeg',
      sejarah: SejarahContent(
        customBlocks: [
          SejarahHeaderBlock(
            title: 'Seksi I • Dinasti, Epigrafi & Asal-Usul',
            useDot: true,
          ),
          SejarahRichCardBlock(
            transparentContainer: true,
            iconType: 'spiral',
            body:
                'Didirikan oleh wangsa Sanjaya Mataram Kuno sezaman dengan Prasasti Canggal (732 M) yang mencatat penegakan Lingga Siwa di Bukit Stirangga.',
          ),
          SejarahYearListCardBlock(
            headerLabel: 'KRONIK PENEMUAN MODERN',
            entries: [
              SejarahYearEntry(
                year: '1804',
                title: 'Catatan Thomas Stamford Raffles',
                body:
                    'Awalnya hanya teridentifikasi 7 kelompok bangunan sehingga dinamai Gedong Pitoe dalam naskah ekspedisi kolonial awal.',
              ),
              SejarahYearEntry(
                year: '1911',
                title: 'Eksplorasi Van Stein Callenfels & Knebel',
                body:
                    'Menemukan kelompok bangunan VIII dan IX yang terkubur di punggung tebing terjal dan vegetasi lebat.',
              ),
              SejarahYearEntry(
                year: '1928',
                title: 'Pemugaran Oudheidkundige Dienst (OD)',
                body:
                    'Dinas Purbakala Hindia Belanda melaksanakan rekonstruksi anastilosis menyeluruh pada Candi I dan Candi II.',
              ),
            ],
          ),
          SejarahHeaderBlock(
            title: 'Seksi III • Konservasi & Geohazard',
            useDot: true,
          ),
          SejarahRichCardBlock(
            imageAsset: 'assets/images/gedong_geohazard.png',
            specBoxes: [
              SpecMiniBox(
                label: 'Tantangan Geologis',
                value: 'Rayapan Lereng Terjal',
                sublabel:
                    'Kemiringan lereng > 35° menuntut drainase porus dan retaining wall tanpa semen sintetis.',
              ),
              SpecMiniBox(
                label: 'Metode Preservasi',
                value: 'Anastilosis Presisi',
                sublabel:
                    'Pemasangan angkur pasak tembaga tahan belerang oleh Balai Pelestarian Kebudayaan X.',
              ),
            ],
          ),
        ],
      ),
      budaya: BudayaContent(
        customBlocks: [
          SejarahRichCardBlock(
            label: 'SEMIOTIKA NAMA',
            badge: 'Jawa Kuno / Kawi',
            title: '"Gedong Songo" & Sakralitas Nawasanga',
            body:
                'Secara harfiah bermakna =="Sembilan Bangunan Gedung"==. Konseptualisasinya mengakar pada kosmologi *Asthadikpalaka* dan *Nawasanga*—pemujaan Dewa Siwa dalam manifestasi Mahadewa pelindung kesembilan penjuru mata angin untuk menstabilkan Pulau Jawa dari pergolakan kosmik dan vulkanisme aktif.',
          ),
          SejarahHeaderBlock(
            title: 'Seksi II • Morfologi Denah & Arsitektur',
            useDot: true,
          ),
          SejarahRichCardBlock(
            subItems: [
              SejarahSubItem(
                iconType: 'none',
                title: 'Candi I & Candi II: Arca Penjaga Ambang',
                rightBadge: 'PINTU TIMUR',
                body:
                    'Struktur batur tunggal persegi beratap limas bertingkat mini. Dilengkapi relung dinding penempatan relikui **Mahakala** (penguasa waktu) dan **Nandiswara** di sisi kiri-kanan gawang pintu.',
              ),
              SejarahSubItem(
                iconType: 'none',
                title: 'Candi III: Ansambel Terlengkap',
                rightBadge: '3 BANGUNAN INTI',
                body:
                    'Menghadap tepat ke barat. Terdiri dari Candi Induk dengan lingga-yoni monolitik, Candi Apit pengapit utara, dan Candi Perwara dengan ornamen *Kala-Makara* berekspresi tajam tanpa rahang bawah khas langgam Jawa Tengah awal.',
              ),
              SejarahSubItem(
                iconType: 'steam',
                accentRose: true,
                title: 'Kawah Belahan Belerang (Agni Kundha)',
                body:
                    'Cekungan fumarol belerang aktif di antara lereng Candi II dan III. Dalam konsepsi teologis purba, uap vulkanik ini disakralkan sebagai manifestasi ~~Agni Kundha~~ (tungku api suci pembersih raga sebelum peziarah mendaki menuju puncak).',
              ),
            ],
          ),
        ],
      ),
    ),

    // =========================================================================
    // 5. PLAOSAN
    // =========================================================================
    CandiMonograph(
      id: 'plaosan',
      orderIndex: 5,
      name: 'Candi Plaosan',
      shortName: 'Plaosan',
      subtitle: 'Jina-Mandira — Candi Kembar Harmoni',
      highlightBadge: 'Simbol kerukunan Hindu-Buddha Mataram Kuno',
      heritageBadge: 'CANDI KEMBAR',
      villageLocation: 'Desa Bugisan',
      regionLocation: 'Klaten, Jawa Tengah',
      heroLocationLine: 'Desa Bugisan, Prambanan, Klaten · ~850 M',
      yearRange: '835–850 M',
      imageAsset: 'assets/images/home/plaosanbg.jpeg',
      sejarah: SejarahContent(
        customBlocks: [
          SejarahHeaderBlock(
            title: 'I. Epigrafi & Ikrar Penyatuan',
            useDot: true,
          ),
          SejarahRichCardBlock(
            iconType: 'temple',
            title: 'Pernikahan Suci Kosmik',
            subtitle: 'Rakai Pikatan × Pramodhawardhani',
            body:
                'Ketika persaingan wangsa mengancam kedamaian Bhumi Mataram, pernikahan antara Rakai Pikatan Dyah Saladu (penganut Hindu Siwa berdarah Sanjaya) dengan putri mahkota Pramodhawardhani / Sri Kahulunnan (penerus trah Syailendra bermazhab Buddha Mahayana) melahirkan salah satu era toleransi religius paling gemilang di Nusantara.',
            quoteLabel: 'PRASASTI PLAOSAN LOR',
            quoteBadge: 'Aksara Kawi Kuno',
            quoteText: '"Anumoda Śrī Mahārāja Rakai Pikatan..."',
            quoteBody:
                '— Bukti autentik pahatan batu yang mendokumentasikan rasa hormat dan persembahan tulus sang raja Hindu untuk tempat peribadatan suci sang permaisuri tercinta, didanai gotong-royong oleh para menteri dan pejabat kerajaan.',
            subItems: [
              SejarahSubItem(
                iconType: 'check',
                body:
                    'Puncak kubah memadukan Stupa Buddhis dengan kemuncak Ratna Hindu.',
              ),
              SejarahSubItem(
                iconType: 'check',
                body:
                    'Gerbang dihiasi paduan ornamen Kala-Makara agung penjaga ambang suci.',
              ),
            ],
          ),
          SejarahHeaderBlock(
            title: 'III. Kronika Lintasan Zaman',
            useDot: true,
          ),
          SejarahTimelineBlock(
            events: [
              ChronicleEvent(
                year: '850 MASEHI',
                tag: '',
                title: 'Pentahtaan & Peresmian Mahligai',
                description:
                    'Pembangunan rampung di bawah prakarsa bersama Rakai Pikatan dan permaisuri Sri Kahulunnan, menjadi pusat suci kosmologi toleransi dan meditasi sangha Buddhis.',
              ),
              ChronicleEvent(
                year: 'ABAD KE-10 M',
                tag: '',
                title: 'Eksodus Dinasti & Keruntuhan Alamiah',
                description:
                    'Letusan dahsyat Gunung Merapi dan perpindahan pusat kekuasaan Mpu Sindok ke Jawa Timur menelantarkan kompleks candi tertimbun lahar dingin dan semak belantara.',
                isAlert: true,
              ),
              ChronicleEvent(
                year: '1860 MASEHI',
                tag: '',
                title: 'Penemuan Ulang oleh Insinyur Kolonial',
                description:
                    'IJ Lamping dan para arkeolog Belanda menemukan gundukan andesit tertimbun tanah sawah, merekam keberadaan candi kembar yang runtuh berantakan.',
              ),
              ChronicleEvent(
                year: '1962 – 1990-AN',
                tag: '',
                title: 'Pemugaran Anastilosis Nasional',
                description:
                    'Dinas Purbakala Republik Indonesia menyusun kembali ribuan bongkahan batu asli layaknya teka-teki raksasa, mengembalikan kemegahan Candi Induk Utara dan Selatan.',
              ),
            ],
          ),
        ],
      ),
      budaya: BudayaContent(
        customBlocks: [
          SejarahHeaderBlock(
            title: 'II. Anatomi Arsitektur Kembar',
            trailing: 'Plaosan Lor & Kidul',
            useDot: true,
          ),
          SejarahRichCardBlock(
            imageAsset: 'assets/images/plaosan_kembar.png',
            title: 'Candi Induk Utara & Selatan',
            body:
                'Dua bangunan bertingkat dua yang identik saling berdampingan menghadap ke barat. Candi Induk Utara menggambarkan **figur-figur wanita** (kebijaksanaan Prajnaparamita), sedangkan Candi Induk Selatan didominasi figur maskulin Bodhisattva.',
            footerRow: [
              '6 Bilik Kamar Suci Kuno',
              'Konstruksi Andesite Berlapis',
            ],
          ),
          SejarahTwoColumnsCardBlock(
            leftIcon: 'sparkles',
            leftTitle: 'Relief Bidadari & Bodhisattva',
            leftBody:
                'Figur anggun wanita kayangan membawa teratai mekar serta figur pangeran dan pendeta suci dengan busana sutra Mataram Kuno terukir hidup di dinding luar.',
            leftFooter: 'FIGUR HUMANIS HALUS',
            rightIcon: 'shield',
            rightTitle: 'Sepasang Dwarapala Kembar',
            rightBody:
                'Berbeda dari arca biasanya yang berdiri galak, Dwarapala Plaosan berposisi berlutut dengan satu kaki santun sembari menggenggam gada pelindung gerbang.',
            rightFooter: 'SIKAP SANTUN PELINDUNG',
          ),
          SejarahRichCardBlock(
            iconType: 'lotus',
            title: '174 Bangunan Pelengkap Perwara',
            badge: 'Pola Mandala',
            body:
                'Kompleks halaman suci dikelilingi pagar parit kuno dan formasi barisan kosmik yang terdiri dari **116 stupa perwara** dan **58 candi perwara** yang disumbangkan oleh para bangsawan vasal Mataram Kuno.',
            statBar: [
              CosmologyStatBox(value: '116', label: 'STUPA PERWARA'),
              CosmologyStatBox(value: '58', label: 'CANDI PERWARA'),
              CosmologyStatBox(value: '3', label: 'HALAMAN BERTINGKAT'),
            ],
          ),
        ],
      ),
    ),

    // =========================================================================
    // 6. SEWU
    // =========================================================================
    CandiMonograph(
      id: 'sewu',
      orderIndex: 6,
      name: 'Candi Sewu',
      shortName: 'Sewu',
      subtitle: 'Manjusrigrha — Rumah Manjusri',
      highlightBadge: 'Kompleks candi Buddha terbesar kedua di Indonesia',
      heritageBadge: 'UNESCO #642',
      villageLocation: 'Kompleks Prambanan',
      regionLocation: 'Klaten, Jawa Tengah',
      heroLocationLine: 'Taman Wisata Prambanan · ~782 – 792 M',
      yearRange: '782–792 M',
      imageAsset: 'assets/images/home/sewubg.jpeg',
      sejarah: SejarahContent(
        customBlocks: [
          SejarahRichCardBlock(
            iconType: 'book',
            title: 'Aksara Pranagari & Bahasa Melayu Kuno',
            subtitle:
                'Prasasti batu bertarikh 714 Saka (792 M) berunsur Sanskerta langka',
            quoteText: '"...dharma iki prasada ngaran nira di Manjusrigrha..."',
            quoteBody:
                '(Bangunan suci keagamaan ini dinamakan Manjusrigrha—Kediaman Agung Bodhisattva Manjusri).',
            subItems: [
              SejarahSubItem(
                iconType: 'none',
                title: 'MANDAT WANGSA SYAILENDRA',
                body:
                    'Diprakarsai semasa kekuasaan Sri Maharaja Rakai Panangkaran dan disempurnakan oleh penerusnya Dharanindra (Raja Indra), prasasti ini memuliakan Bodhisattva Manjusri sebagai perwujudan intelek murni dan penerang ketidaktahuan.',
              ),
            ],
          ),
          SejarahHeaderBlock(
            eyebrow: 'KONSERVASI & RESTORASI ARKEOLOGI',
            title: 'Dinamika Gempa & Anastilosis',
          ),
          SejarahRichCardBlock(
            imageAsset: 'assets/images/sewu_restorasi.png',
            body:
                'Guncangan hebat 27 Mei 2006 meruntuhkan kubah atas dan meretakkan dinding bilik Candi Induk. Pemulihan cermat (anastilosis) melibatkan pemilahan ribuan fragmen batu andesit vulkanik asli.',
            subItems: [
              SejarahSubItem(
                iconType: 'flask',
                title: 'Penguncian Serat Karbon Modern',
                body:
                    'Carbon-fiber dowels disematkan tanpa merusak keaslian struktur batu kuno.',
              ),
              SejarahSubItem(
                iconType: 'tools',
                title: 'Metode Kuncian Purba Andesit',
                body:
                    'Penerapan ulang sistem takikan ekor burung (dovetail joints) khas Sailendra.',
              ),
            ],
          ),
        ],
      ),
      budaya: BudayaContent(
        customBlocks: [
          SejarahRichCardBlock(
            body:
                'Berjarak hanya 800 meter di utara kompleks Siwa Prambanan, Manjusrigrha berdiri sebagai mahakarya kembar wangsa Sailendra—sebuah kosmogram batu nan sakral tempat filsafat Prajnaparamita berpadu dengan ketajaman pedang intelektual Mahayana.',
          ),
          SejarahRichCardBlock(
            label: 'PUSAT MONASTIK TERBESAR KEDUA',
            badgeRose: true,
            body:
                'Merupakan kompleks candi Buddha terbesar kedua di Nusantara setelah Borobudur. Kompleks ini dirancang tidak sekadar untuk pemujaan, melainkan pusat universitas vihara (Mahavihara) terpadu setara Nalanda di India Timur.',
          ),
        ],
      ),
    ),

    // =========================================================================
    // 7. SUKUH
    // =========================================================================
    CandiMonograph(
      id: 'sukuh',
      orderIndex: 7,
      name: 'Candi Sukuh',
      shortName: 'Sukuh',
      subtitle: 'Punden Berundak Ruwatan Sudamala',
      highlightBadge: 'Candi Kamasutra',
      heritageBadge: 'The Last Temple (Candi Hindu Terakhir)',
      villageLocation: 'Desa Sukuh, Desa Berjo',
      regionLocation: 'Karanganyar, Jawa Tengah',
      heroLocationLine: 'Lereng barat G. Lawu, Desa Sukuh, Desa Berjo · 1437 M',
      yearRange: '1437–1459 M',
      imageAsset: 'assets/images/home/sukuhbg.jpeg',
      sejarah: SejarahContent(
        customBlocks: [
          SejarahTopStatsRowBlock(
            items: [
              SpecMiniBox(
                label: 'Langgam Arsitektur',
                value: 'Punden',
                sublabel: 'Berundak Khas Lawu',
              ),
              SpecMiniBox(
                label: 'Fungsi Utama',
                value: 'Ruwatan',
                sublabel: 'Penyucian Jiwa',
              ),
              SpecMiniBox(
                label: 'Afiliasi Rohani',
                value: 'Hyang',
                sublabel: 'Bhatara Siwa-Durga',
              ),
            ],
          ),
          SejarahHeaderBlock(
            eyebrow: 'KONTEKS HISTORIS',
            title: 'Runtuhnya Majapahit & Kebangkitan Megalitikum',
            useDot: true,
          ),
          SejarahRichCardBlock(
            body:
                'Pada penghujung abad ke-15, imperium Majapahit diguncang oleh pertikaian suksesi berdarah pasca-pemerintahan Hayam Wuruk, terutama Perang Paregreg (1404–1406 M). Keruntuhan otoritas keraton, kelaparan, dan wabah menciptakan kecemasan kosmis mendalam (zaman kalatida).',
            subItems: [
              SejarahSubItem(
                iconType: 'lotus',
                title: 'Sinkretisme Indigenous Austronesia',
                body:
                    'Masyarakat pedalaman Jawa Timur dan Jawa Tengah beralih menjauh dari langgam candi berornamen rumit dataran rendah, mendaki lereng sakral Gunung Lawu untuk menghidupkan kembali pemujaan leluhur (Hyang) melalui teras berundak megalitikum kuno.',
              ),
            ],
            afterBody:
                'Struktur utama Candi Sukuh berupa piramida terpancung trapesium tanpa atap kerucut menjulang. Bentuk unik ini kerap memicu komparasi visual dengan piramida peradaban Maya di Mesoamerika, padahal sesungguhnya merupakan evolusi murni konsep punden berundak Nusantara pra-Hindu.',
          ),
          SejarahHeaderBlock(
            title: 'Kronogram Candrasengkala (Sengkalan Memet)',
            useIcon: true,
          ),
          SejarahRichCardBlock(
            transparentContainer: true,
            body:
                'Pahatan relief kriptik pada ambang gerbang yang merekam angka tahun berdirinya candi:',
          ),
          SejarahRichCardBlock(
            badge: 'GERBANG UTAMA DEPAN',
            rightYear: '1359 Saka / 1437 M',
            title: '“Gapura Buto Mangan Wong”',
            body:
                'Pahatan raksasa (buto) buas yang sedang menelan manusia bulat-bulat. Nilai kata sandi: Gapura (9), Buto (5), Mangan (3), Wong (1) dibaca terbalik menjadi 1359 Saka, penanda pembangunan gerbang barat candi.',
          ),
          SejarahRichCardBlock(
            badge: 'BALOK AMBANG SISI BELAKANG',
            badgeRose: true,
            rightYear: '1359 Saka / 1437 M',
            title: '“Gajah Wiwaha Bhumi”',
            body:
                'Relief figur gajah jantan mengenakan pelana surya (Gajah = 8, Wiwaha = 5, Bhumi = 1), menegaskan tahun penetapan mandala suci sebagai suaka pembebasan kutukan pada tanah bumi Lawu.',
          ),
          SejarahZoneCardBlock(
            title: 'Zonasi Mandala Candi Sukuh',
            subtitle:
                'Candi Sukuh dibagi menjadi tiga teras bertingkat berorientasi timur-barat (menghadap puncak Lawu):',
            rows: [
              SejarahZoneRow(
                number: 1,
                title: 'Teras I: Gerbang Kalatida',
                rightLabel: 'Zona Profan (Bhur)',
              ),
              SejarahZoneRow(
                number: 2,
                title: 'Teras II: Ruang Ruwat Sudamala',
                rightLabel: 'Zona Transisi (Bhurwah)',
              ),
              SejarahZoneRow(
                number: 3,
                title: 'Teras III: Piramida & Altar Kura-Kura',
                rightLabel: 'Zona Tersuci (Swah)',
              ),
            ],
          ),
        ],
      ),
      budaya: BudayaContent(
        customBlocks: [
          SejarahRichCardBlock(
            body:
                'Di lereng barat Gunung Lawu, Candi Sukuh memperlihatkan wajah berbeda arsitektur Jawa. Teras berundak, bangunan utama berbentuk piramida terpancung, dan reliefnya mempertemukan tradisi Hindu dengan gagasan penyucian diri.',
          ),
          SejarahEditorialBlock(
            eyebrow: 'AKHIR MASA MAJAPAHIT',
            title: 'Tiga teras menuju ruang sakral',
            body:
                'Kompleks Sukuh tersusun atas tiga teras yang semakin meninggi. Tangga dan gerbang menuntun pengunjung menuju bangunan utama. Bentuknya mengingatkan pada punden berundak, bukan susunan candi tinggi seperti Prambanan.',
          ),
          SejarahEditorialBlock(
            title: 'Sudamala & pembebasan diri',
            body:
                'Relief Sudamala mengisahkan Sadewa yang membebaskan Dewi Durga dari kutukan. Kisah ini berkaitan dengan ruwatan: pemulihan dan pelepasan dari keadaan yang tidak baik. Pahatan tokoh serta adegannya menjadi pintu untuk membaca pandangan spiritual masyarakat saat itu.',
            calloutBox:
                'Kemiripan bentuk dengan piramida di tempat lain tidak membuktikan hubungan langsung antarperadaban.',
          ),
          SejarahEditorialBlock(
            title: 'Simbol kehidupan & kesuburan',
            body:
                'Relief dan arca di Sukuh memuat simbol tubuh, kesuburan, serta kisah tokoh seperti Bima dan Garuda. Pahami semuanya dalam konteks keagamaan Jawa abad ke-15. Angka tahun pada situs menjadi salah satu petunjuk penting penanggalan kompleks ini.',
            footerCaps: 'WARISAN HINDU · LERENG GUNUNG LAWU',
          ),
        ],
      ),
    ),

    // =========================================================================
    // 8. CETHO
    // =========================================================================
    CandiMonograph(
      id: 'cetho',
      orderIndex: 8,
      name: 'Candi Cetho',
      shortName: 'Cetho',
      subtitle: '13 Teras Sakral di Atas Awan',
      highlightBadge: 'Candi Kamasutra',
      heritageBadge: 'The Last Temple (Candi Hindu Terakhir)',
      villageLocation: 'Desa Gumeng, Jenawi',
      regionLocation: 'Karanganyar, Jawa Tengah',
      heroLocationLine: 'Desa Gumeng, Jenawi, Karanganyar · 1437 M',
      yearRange: '1437–1475 M',
      imageAsset: 'assets/images/home/cethobg.jpeg',
      sejarah: SejarahContent(
        dynastyTitle: null,
        headlineTitle: 'Jejak Terakhir Brawijaya V & Era Keemasan Punden',
        dynastyCards: [
          DynastyInfoCard(
            iconType: 'epigraphy',
            label: 'PRASASTI BERANGKA SAKA 1397',
            title: '"Pelling ikang patapan kudur ring cetra sungsang..."',
            italicTitle: true,
            body:
                'Didirikan pada paruh akhir abad ke-15 Masehi menjelang keruntuhan Kemaharajaan Majapahit. Kala pergolakan politik melanda ibukota Wilwatikta di dataran rendah Trowulan, Prabu Brawijaya V beserta para pendeta keraton mendaki lereng barat Gunung Lawu untuk mendirikan tempat ruwat pembersihan jiwa.',
          ),
        ],
      ),
      budaya: BudayaContent(
        customBlocks: [
          SejarahRichCardBlock(
            iconType: 'book',
            label: 'ETIMOLOGI: "CETHO" (JAWA KUNA)',
            body:
                'Secara harfiah bermakna "cetha" / jelas / gamblang. Memiliki dua lapis makna sakral: kejernihan pandang bentang alam lembah Surakarta dari ketinggian halimun, serta kejernihan mata batin (eneng-ening) yang dicapai para petapa punden.',
          ),
          SejarahRichCardBlock(
            imageAsset: 'assets/images/cetho_kurma.png',
            label: 'TERAS VII • SIMBOL KOSMOGONI PURBA',
            title: 'Pahatan Penyu Raksasa Kurma & Kalacakra',
            body:
                'Peralihan radikal dari gaya arsitektur candi India abad VIII ke langgam megalitikum punden berundak asli Austronesia pra-Hindu.',
          ),
          SejarahHeaderBlock(
            title: 'Filosofi 13 Teras Berundak',
            useDot: true,
          ),
          SejarahRichCardBlock(
            transparentContainer: true,
            body:
                'Berbeda dengan candi tunggal silindris Jawa Tengah, Cetho dibangun linier membujur dari barat ke timur dengan 13 teras meninggi secara berangsur, melambangkan tahapan penyucian sukma menuju Nirwana.',
          ),
          SejarahRichCardBlock(
            circleBadge: 'I-VI',
            title: 'Pelataran Pembersihan & Gapura Bentar',
            badge: 'Tingkat Fisik',
            body:
                'Ditandai oleh candi bentar yang menyerupai sayap terbelah dua. Berfungsi sebagai batas profan dan sakral tempat para peziarah membasuh kaki dan melepaskan keterikatan duniawi sebelum menapaki undakan batu curam.',
          ),
          SejarahRichCardBlock(
            circleBadge: 'VII',
            circleGold: true,
            title: 'Altar Kura-Kura & Poros Kesuburan',
            badge: 'Titik Ruwat',
            body:
                'Altar batu andesit datar berwujud kura-kura raksasa membentang menyerupai matahari kembar. Di atas punggungnya terpahat lingga-yoni sepanjang 2 meter yang merepresentasikan penciptaan alam semesta (Samudramanthana) dan pelepasan kutuk dosa (ruwat).',
          ),
          SejarahRichCardBlock(
            circleBadge: 'VIII-XII',
            title: 'Petilasan & Bilik Hening Brahmana',
            badge: 'Tingkat Jiwa',
            body:
                'Situs pendopo persembahan sesaji, patung penjaga Dwarapala berparas arkais, serta petilasan Kyai Ageng Krincingwesi. Teras ini dikhususkan bagi para pertapa tingkat lanjut untuk pemusatan samadhi.',
          ),
          SejarahRichCardBlock(
            circleBadge: 'XIII',
            circleGold: true,
            title: 'Puncak Sakral: Piramida Berundak',
            badge: 'Moksha / Sanghyang',
            body:
                'Puncak tertinggi dan terpenting. Berdiri bangunan menyerupai piramida terpancung tertutup tanpa arca di dalamnya. Struktur kubus andesit ini menghadap langsung ke barat ke arah puncak Gunung Lawu—istananya Hyang Widhi Wasa dan arwah leluhur Majapahit.',
          ),
          SejarahHeaderBlock(
            title: 'Tradisi Keagamaan Kontemporer',
            useDot: true,
          ),
          SejarahRichCardBlock(
            imageAsset: 'assets/images/cetho_tawur.png',
            body:
                'Berbeda dengan banyak candi di Jawa yang kini berstatus semata museum arkeologi mati, Candi Cetho adalah candi hidup (living monument). Masyarakat lereng Lawu beragama Hindu Dharma dan penghayat Kejawen rutin menyelenggarakan upacara Tawur Kesanga, perayaan Galungan, hingga sembahyang Tilem dan Purnama di antara kabut dingin.',
            subItems: [
              SejarahSubItem(
                iconType: 'check',
                body: 'Etika Berbusana: Kain Poleng Wajib',
              ),
            ],
          ),
        ],
      ),
    ),

    // =========================================================================
    // 9. PRAMBANAN
    // =========================================================================
    CandiMonograph(
      id: 'prambanan',
      orderIndex: 9,
      name: 'Candi Prambanan',
      shortName: 'Prambanan',
      subtitle: 'Siwagrha — Istana Agung Trimurti',
      highlightBadge: 'Candi Rara Jonggrang',
      heritageBadge: 'Candi Hindu terbesar di Jawa kuno',
      villageLocation: 'Perbatasan Sleman dan Klaten',
      regionLocation: 'Sleman & Klaten',
      heroLocationLine: 'Perbatasan Sleman dan Klaten · ~850 – 856 M',
      yearRange: '850–856 M',
      imageAsset: 'assets/images/home/prambananbg.jpeg',
      sejarah: SejarahContent(
        dynastySubtitle: 'Wangsa Sanjaya',
        dynastyCards: [
          DynastyInfoCard(
            iconType: 'etymology',
            label: 'NAMA PRASASTI',
            title: 'Siwagrha (Rumah Siwa)',
            body:
                'Dalam Prasasti Siwagrha (856 M), kompleks megah ini disebut Siwagrha—dipersembahkan bagi Trimurti (Siwa, Wisnu, dan Brahma) sebagai puncak kejayaan arsitektur Hindu Mataram Kuno.',
          ),
          DynastyInfoCard(
            iconType: 'founder',
            label: 'Pendiri & Peresmian',
            title: 'Rakai Pikatan & Rakai Kayuwangi',
            body:
                'Mulai dibangun sekitar tahun 850 M oleh Rakai Pikatan dan diresmikan pada 856 M oleh Rakai Kayuwangi, menandai kebangkitan kejayaan Wangsa Sanjaya.',
          ),
          DynastyInfoCard(
            iconType: 'architect',
            label: 'Pencapaian Struktur',
            title: 'Menara Candi Siwa 47 Meter',
            badge: '240 BANGUNAN',
            body:
                'Candi Siwa menjulang setinggi 47 meter sebagai candi Hindu tertinggi di Indonesia, dikelilingi candi Wahana, Apit, dan 224 candi Perwara.',
          ),
        ],
        chronicleRange: '850 M – 1991 M',
        timelineEvents: [
          ChronicleEvent(
            year: '856 Masehi',
            tag: 'Prasasti Siwagrha',
            title: 'Peresmian Kompleks Siwagrha',
            description:
                'Peresmian kompleks candi agung sekaligus pengalihan aliran Sungai Opak agar mengelilingi kawasan suci.',
            isHighlight: true,
          ),
          ChronicleEvent(
            year: 'Abad ke-16 M',
            tag: 'Gempa Besar',
            title: 'Runtuh Akibat Gempa Tektonik',
            description:
                'Gempa besar meruntuhkan sebagian besar menara candi, melahirkan kisah legenda rakyat Roro Jonggrang.',
          ),
          ChronicleEvent(
            year: '1918 – 1953 M',
            tag: 'Restorasi Agung',
            title: 'Pemugaran Candi Siwa Selesai',
            description:
                'Candi Siwa setinggi 47 meter berhasil dipugar tuntas dan diresmikan Presiden Soekarno pada tahun 1953.',
          ),
          ChronicleEvent(
            year: '1991 Masehi',
            tag: 'Warisan Dunia',
            title: 'Penetapan Situs Warisan Dunia UNESCO',
            description:
                'Resmi terdaftar sebagai UNESCO World Heritage Site #642.',
          ),
        ],
        epigraphySubtitle: 'Prasasti Otentik',
        epigraphy: EpigraphyProof(
          title: 'Prasasti Siwagrha (856 M)',
          yearBadge: 'Tahun 856 M',
          quoteLabel: 'PRASASTI JAWA KUNO',
          quoteText: '"...śiwagṛha mahāprāsāda..."',
          translationText:
              'Terjemahan Kurasi: Menggambarkan kemegahan gugusan candi agung Siwagrha beserta taman dan sungai yang dialirkan di sisinya.',
        ),
      ),
      budaya: BudayaContent(
        customBlocks: [
          SejarahRichCardBlock(
            iconType: 'smile',
            badgeRose: true,
            title: 'Arsitektur & Relief',
            body:
                'Kompleks ini mengikuti kosmologi Hindu yang membagi ruang menjadi tiga zona vertikal dan horizontal: Bhurloka (dunia fana/bawah), Bhuwarloka (dunia manusia yang telah disucikan/tengah), dan Swarloka (dunia para dewa/puncak). Terdapat tiga candi utama (Trimurti): Candi Siwa (setinggi 47 meter di tengah), Candi Wisnu (utara), dan Candi Brahma (selatan), yang masing-masing berhadapan dengan candi wahana (kendaraan dewa) yaitu Nandi, Garuda, dan Angsa. Dinding langkan Candi Siwa dan Brahma memahat kisah epik Ramayana, sedangkan Candi Wisnu memahat kisah Kresnayana.',
          ),
          SejarahHeaderBlock(
            eyebrow: 'BAGIAN II • FAKTA',
            title: 'LEGENDA RORO JONGGRANG',
          ),
          SejarahRichCardBlock(
            iconType: 'epigraphy',
            badgeRose: true,
            label: 'RORO JONGGRANG',
            body:
                'Dalam tradisi lisan masyarakat lokal, berdirinya Prambanan dikaitkan dengan kisah cinta tak berbalas antara Bandung Bondowoso (putra Raja Pengging yang sakti) dan Roro Jonggrang (putri Prabu Baka yang tewas di tangan Bandung Bondowoso). Enggan menikahi pembunuh ayahnya, Roro Jonggrang mengajukan syarat mustahil: membangun 1.000 candi dan dua sumur dalam waktu satu malam sebelum matahari terbit.',
            subItems: [
              SejarahSubItem(
                iconType: 'book',
                body:
                    'Dengan bantuan pasukan jin, Bandung Bondowoso hampir menyelesaikan 999 candi. Panik melihat hal tersebut, Roro Jonggrang membangunkan para gadis desa untuk menumbuk lesung dan membakar jerami di sisi timur agar tampak seperti fajar menyingsing serta memicu ayam berkokok. Para jin mengira pagi telah tiba dan lari meninggalkan pekerjaan. Mengetahui tipu muslihat itu, Bandung Bondowoso murka dan mengutuk Roro Jonggrang menjadi batu untuk menggenapi candi ke-1.000. Arca Durga Mahisasuramardini di ruang utara Candi Siwa hingga kini dikenal masyarakat sebagai wujud batu Roro Jonggrang.',
              ),
            ],
          ),
        ],
      ),
    ),
  ];
}
