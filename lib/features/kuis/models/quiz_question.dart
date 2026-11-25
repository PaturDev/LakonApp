class QuizQuestion {
  final String id;
  final String category;
  final String question;
  final String imageUrl;
  final List<String> options; // [Opsi A, Opsi B, Opsi C, Opsi D]
  final int correctOptionIndex; // 0 = A, 1 = B, 2 = C, 3 = D
  final String explanation;
  final String source;
  final String whyCorrectTitle;
  final String whyCorrectBody;
  final String topicName;

  const QuizQuestion({
    required this.id,
    required this.category,
    required this.question,
    required this.imageUrl,
    required this.options,
    required this.correctOptionIndex,
    required this.explanation,
    required this.source,
    required this.whyCorrectTitle,
    required this.whyCorrectBody,
    required this.topicName,
  });

  /// Mengubah URL dashboard preview Supabase (halaman HTML) menjadi URL gambar publik Storage yang valid.
  /// Contoh:
  /// `https://supabase.com/dashboard/project/<ref>/storage/files/buckets/<bucket>?preview=<file>`
  /// menjadi:
  /// `https://<ref>.supabase.co/storage/v1/object/public/<bucket>/<file>`
  static String normalizeImageUrl(String rawUrl) {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return '';

    final uri = Uri.tryParse(trimmed);
    if (uri == null) return trimmed;

    // Deteksi link dashboard Supabase:
    // https://supabase.com/dashboard/project/{ref}/storage/(files/)?buckets/{bucket}?preview={path}
    if (uri.host.contains('supabase.com') &&
        uri.pathSegments.contains('dashboard')) {
      final projectIdx = uri.pathSegments.indexOf('project');
      final bucketsIdx = uri.pathSegments.indexOf('buckets');
      final previewFile = uri.queryParameters['preview'];

      if (projectIdx != -1 &&
          projectIdx + 1 < uri.pathSegments.length &&
          bucketsIdx != -1 &&
          bucketsIdx + 1 < uri.pathSegments.length &&
          previewFile != null &&
          previewFile.isNotEmpty) {
        final projectRef = uri.pathSegments[projectIdx + 1];
        final bucket = uri.pathSegments[bucketsIdx + 1];
        final cleanPath = previewFile.startsWith('/')
            ? previewFile.substring(1)
            : previewFile;
        final encodedPath = cleanPath
            .split('/')
            .map(Uri.encodeComponent)
            .join('/');
        return 'https://$projectRef.supabase.co/storage/v1/object/public/$bucket/$encodedPath';
      }
    }

    return trimmed;
  }

  factory QuizQuestion.fromMap(Map<String, dynamic> map) {
    List<String> parsedOptions = [];
    if (map['options'] is List) {
      parsedOptions = List<String>.from(map['options']);
    } else {
      parsedOptions = [
        (map['opsi_a'] ?? map['jawaban_a'] ?? 'Pilihan A').toString(),
        (map['opsi_b'] ?? map['jawaban_b'] ?? 'Pilihan B').toString(),
        (map['opsi_c'] ?? map['jawaban_c'] ?? 'Pilihan C').toString(),
        (map['opsi_d'] ?? map['jawaban_d'] ?? 'Pilihan D').toString(),
      ];
    }

    int correctIdx = 0;
    final rawCorrect =
        map['correct_option_index'] ?? map['jawaban_benar'] ?? map['jawaban'];
    if (rawCorrect is int) {
      correctIdx = rawCorrect.clamp(0, 3);
    } else if (rawCorrect is String) {
      final upper = rawCorrect.trim().toUpperCase();
      if (upper == 'A') {
        correctIdx = 0;
      } else if (upper == 'B') {
        correctIdx = 1;
      } else if (upper == 'C') {
        correctIdx = 2;
      } else if (upper == 'D') {
        correctIdx = 3;
      } else {
        final matchIndex = parsedOptions.indexWhere(
          (o) => o.toLowerCase() == rawCorrect.trim().toLowerCase(),
        );
        if (matchIndex != -1) correctIdx = matchIndex;
      }
    }

    return QuizQuestion(
      id: (map['id'] ?? '').toString(),
      category: (map['kategori'] ?? map['category'] ?? 'SITUS BERSEJARAH')
          .toString()
          .toUpperCase(),
      question:
          (map['pertanyaan'] ?? map['soal'] ?? map['question'] ?? '').toString(),
      imageUrl: normalizeImageUrl(
        (map['gambar_soal'] ?? map['image_url'] ?? map['gambar'] ?? '')
            .toString(),
      ),
      options: parsedOptions,
      correctOptionIndex: correctIdx,
      explanation: (map['pembahasan'] ??
              map['penjelasan'] ??
              map['explanation'] ??
              'Penjelasan untuk pertanyaan ini.')
          .toString(),
      source: (map['sumber'] ??
              map['source'] ??
              'Sumber: Ensiklopedia Warisan Budaya Jawa')
          .toString(),
      whyCorrectTitle: (map['judul_alasan'] ??
              map['why_correct_title'] ??
              'Pahami konteks sejarah dan budaya')
          .toString(),
      whyCorrectBody: (map['isi_alasan'] ??
              map['why_correct_body'] ??
              'Memahami detail lokasi, motif, dan tokoh membantu kita mengenal warisan budaya secara utuh.')
          .toString(),
      topicName: (map['topik'] ?? map['topic_name'] ?? 'Materi').toString(),
    );
  }
}

const List<QuizQuestion> placeholderQuestions = [
  QuizQuestion(
    id: '1',
    category: 'BOROBUDUR · BENTUK',
    question: 'Candi manakah yang memiliki 72 stupa berlubang?',
    imageUrl: 'assets/images/home/borobudurbg.jpeg',
    options: [
      'Candi Mendut',
      'Candi Borobudur',
      'Candi Plaosan',
      'Candi Sewu',
    ],
    correctOptionIndex: 1,
    explanation:
        'Candi Borobudur memiliki 72 stupa berlubang yang tersusun melingkar di tiga teras Arupadhatu, mengelilingi satu stupa induk terbesar di puncaknya.',
    source: 'Sumber: UNESCO - Borobudur Temple Compounds',
    whyCorrectTitle: 'Susunan Arupadhatu Borobudur',
    whyCorrectBody:
        'Di teras melingkar Borobudur terdapat 32, 24, dan 16 stupa berlubang (total 72 stupa) yang masing-masing menaungi arca Buddha.',
    topicName: 'Candi Borobudur',
  ),
  QuizQuestion(
    id: '2',
    category: 'BOROBUDUR · LOKASI',
    question: 'Di kota atau kabupaten mana Candi Borobudur berada?',
    imageUrl: 'assets/images/semua/borobudurB.jpeg',
    options: [
      'Kota Semarang',
      'Kabupaten Magelang',
      'Kota Surakarta',
      'Kabupaten Klaten',
    ],
    correctOptionIndex: 1,
    explanation:
        'Borobudur berada di Kabupaten Magelang, Jawa Tengah. Candi Buddha ini dibangun pada abad VIII–IX pada masa Dinasti Syailendra.',
    source: 'Sumber: UNESCO - Borobudur Temple Compounds',
    whyCorrectTitle: 'Bedakan kota dan kabupaten',
    whyCorrectBody:
        'Kabupaten Magelang adalah wilayah administratif tempat kompleks Candi Borobudur berdiri.',
    topicName: 'Candi Borobudur',
  ),
  QuizQuestion(
    id: '3',
    category: 'MENDUT · TRILOGI',
    question: 'Candi Mendut membentuk satu garis lurus ziarah bersama Pawon dan candi apa?',
    imageUrl: 'assets/images/home/mendutbg.jpeg',
    options: [
      'Candi Prambanan',
      'Candi Borobudur',
      'Candi Sukuh',
      'Candi Cetho',
    ],
    correctOptionIndex: 1,
    explanation:
        'Candi Mendut, Candi Pawon, dan Candi Borobudur berdiri dalam satu garis lurus yang diyakini sebagai jalur ritual peziarahan umat Buddha masa Syailendra.',
    source: 'Sumber: Balai Pelestarian Kebudayaan',
    whyCorrectTitle: 'Poros sakral Magelang',
    whyCorrectBody:
        'Ketiga candi ini berjarak sekitar 3 km dari Mendut ke Borobudur dengan Pawon berada di antaranya.',
    topicName: 'Candi Mendut',
  ),
  QuizQuestion(
    id: '4',
    category: 'PAWON · RELIEF',
    question: 'Relief pohon pemenuh harapan yang terkenal di dinding Candi Pawon disebut?',
    imageUrl: 'assets/images/home/pawonbg.jpeg',
    options: [
      'Pohon Bodhi',
      'Pohon Kalpataru',
      'Pohon Beringin',
      'Pohon Cendana',
    ],
    correctOptionIndex: 1,
    explanation:
        'Dinding Candi Pawon dihiasi relief Kalpataru, pohon kehidupan yang diapit makhluk kahyangan Kinnara-Kinnari sebagai simbol kemakmuran.',
    source: 'Sumber: Ensiklopedia Candi Jawa Tengah',
    whyCorrectTitle: 'Simbol kemakmuran Kalpataru',
    whyCorrectBody:
        'Kalpataru melambangkan keseimbangan alam dan harapan kesejahteraan dalam tradisi klasik Jawa.',
    topicName: 'Candi Pawon',
  ),
  QuizQuestion(
    id: '5',
    category: 'PRAMBANAN · SEJARAH',
    question: 'Candi Prambanan dipersembahkan kepada tiga dewa utama Hindu yang disebut?',
    imageUrl: 'assets/images/home/prambananbg.jpeg',
    options: [
      'Triratna',
      'Trimurti',
      'Trihitakarana',
      'Tripitaka',
    ],
    correctOptionIndex: 1,
    explanation:
        'Prambanan memiliki tiga candi utama bagi Trimurti: Candi Siwa di tengah sebagai candi tertinggi, diapit Candi Wisnu dan Candi Brahma.',
    source: 'Sumber: UNESCO - Prambanan Temple Compounds',
    whyCorrectTitle: 'Tiga candi utama Trimurti',
    whyCorrectBody:
        'Candi Siwa menjulang setinggi sekitar 47 meter sebagai pusat kompleks Prambanan.',
    topicName: 'Candi Prambanan',
  ),
  QuizQuestion(
    id: '6',
    category: 'PLAOSAN · HARMONI',
    question: 'Candi Plaosan dikenal sebagai simbol harmonisasi dua tradisi agama, yaitu?',
    imageUrl: 'assets/images/home/plaosanbg.jpeg',
    options: [
      'Hindu dan Buddha',
      'Animisme dan Hindu',
      'Buddha dan Konghucu',
      'Siwa dan Kapitayan',
    ],
    correctOptionIndex: 0,
    explanation:
        'Candi Plaosan memadukan unsur arsitektur Hindu (Sanjaya) dan Buddha (Syailendra), mencerminkan kerukunan pernikahan Rakai Pikatan dan Pramodawardhani.',
    source: 'Sumber: Balai Pelestarian Kebudayaan DIY & Jateng',
    whyCorrectTitle: 'Akulturasi dua wangsa besar',
    whyCorrectBody:
        'Candi kembar Plaosan Lor dan Kidul memadukan stupa khas Buddha dengan bentuk atap meruncing khas Hindu.',
    topicName: 'Candi Plaosan',
  ),
  QuizQuestion(
    id: '7',
    category: 'SEWU · MANDALA',
    question: 'Nama kuno Candi Sewu yang tercatat dalam Prasasti Kelurak (782 M) adalah?',
    imageUrl: 'assets/images/home/sewubg.jpeg',
    options: [
      'Sivagrha',
      'Manjusrigrha',
      'Venuvana',
      'Bhumisambhara',
    ],
    correctOptionIndex: 1,
    explanation:
        'Candi Sewu semula bernama Manjusrigrha ("Rumah Manjusri") dan merupakan kompleks candi Buddha terbesar kedua di Indonesia setelah Borobudur.',
    source: 'Sumber: Prasasti Kelurak & Manjusrigrha',
    whyCorrectTitle: 'Manjusrigrha di utara Prambanan',
    whyCorrectBody:
        'Kompleks Candi Sewu dikelilingi 240 candi perwara yang tersusun dalam pola mandala.',
    topicName: 'Candi Sewu',
  ),
  QuizQuestion(
    id: '8',
    category: 'GEDONG SONGO · GEOGRAFI',
    question: 'Di lereng gunung manakah gugusan Candi Gedong Songo berada?',
    imageUrl: 'assets/images/home/gedongbg.jpeg',
    options: [
      'Gunung Merapi',
      'Gunung Ungaran',
      'Gunung Lawu',
      'Gunung Sumbing',
    ],
    correctOptionIndex: 1,
    explanation:
        'Candi Gedong Songo terletak di lereng selatan Gunung Ungaran, Kabupaten Semarang, pada ketinggian sekitar 1.200 mdpl.',
    source: 'Sumber: Dinas Kebudayaan Jawa Tengah',
    whyCorrectTitle: 'Candi pegunungan era Mataram Kuno',
    whyCorrectBody:
        'Letaknya di dataran tinggi yang berdekatan dengan kawah belerang mencerminkan konsep gunung sebagai tempat suci para dewa.',
    topicName: 'Candi Gedong Songo',
  ),
  QuizQuestion(
    id: '9',
    category: 'SUKUH · ARSITEKTUR',
    question: 'Bentuk bangunan utama Candi Sukuh di Karanganyar sangat unik karena menyerupai?',
    imageUrl: 'assets/images/home/sukuhbg.jpeg',
    options: [
      'Stupa lonceng melingkar',
      'Piramida terpancung trapesium',
      'Menara kembar bertingkat',
      'Gapura paduraksa melengkung',
    ],
    correctOptionIndex: 1,
    explanation:
        'Candi Sukuh dibangun pada abad ke-15 di akhir era Majapahit dengan struktur punden berundak berbentuk piramida terpancung yang unik.',
    source: 'Sumber: Balai Pelestarian Kebudayaan Jawa Tengah',
    whyCorrectTitle: 'Punden berundak akhir Majapahit',
    whyCorrectBody:
        'Bentuk trapesium Candi Sukuh memadukan tradisi megalitik Nusantara dengan pengaruh Hindu akhir.',
    topicName: 'Candi Sukuh',
  ),
  QuizQuestion(
    id: '10',
    category: 'CETHO · ARSITEKTUR',
    question: 'Candi Cetho berdiri di lereng barat Gunung Lawu dengan susunan teras berundak sebanyak?',
    imageUrl: 'assets/images/home/cethobg.jpeg',
    options: [
      '5 teras berundak',
      '9 teras berundak',
      '13 teras berundak',
      '20 teras berundak',
    ],
    correctOptionIndex: 2,
    explanation:
        'Candi Cetho yang berada di ketinggian 1.496 mdpl memiliki 13 teras berundak yang menanjak menghadap ke arah puncak Gunung Lawu.',
    source: 'Sumber: Ensiklopedia Warisan Budaya Jawa',
    whyCorrectTitle: '13 teras sakral lereng Lawu',
    whyCorrectBody:
        'Setiap teras melambangkan tahapan penyucian diri menuju bagian paling suci di teras teratas.',
    topicName: 'Candi Cetho',
  ),
];

