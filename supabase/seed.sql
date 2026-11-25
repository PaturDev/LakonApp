-- ==============================================================================
-- LAKONAPP: SEED DATA (3 CANDI PERTAMA & MISI HARIAN)
-- File: supabase/seed.sql
-- ==============================================================================

-- 1. SEED DATA TABEL: temples
INSERT INTO public.temples (
    id,
    order_index,
    name,
    era,
    location,
    short_description,
    hero_image_url,
    audio_duration,
    model_3d_url,
    detail_sections
) VALUES
(
    'borobudur',
    1,
    'Candi Borobudur',
    'Wangsa Syailendra • Abad 8-9 Masehi',
    'Borobudur, Magelang, Jawa Tengah',
    'Monumen Buddha Mahayana terbesar di dunia yang tersusun dari jutaan balok batu andesit dengan rancangan kosmologi bertingkat.',
    'https://images.unsplash.com/photo-1596402184320-417e7178b2cd?q=80&w=1200&auto=format&fit=crop',
    '14 mnt audio',
    'https://oxfzvwebbbemmvrmmuxj.supabase.co/storage/v1/object/public/borobudur.glb/model-v1.glb',
    '[
        {
            "section_type": "history_quote",
            "title": "Asal Usul & Prasasti Pendirian",
            "intro_text": "Candi Borobudur diperkirakan mulai dibangun pada masa pemerintahan Samaratungga sekitar tahun 824 Masehi. Bangunan megah ini mencerminkan puncak kejayaan seni rupa dan arsitektur wangsa Syailendra di pedalaman Jawa Tengah.",
            "inscription_quote": "Bhumisambharabhadra — Gunung kumpulan kebajikan dari sepuluh tingkatan Bodhisattva demi pencerahan jagat semesta.",
            "inscription_source": "Prasasti Karangtengah (824 M) & Tri Tepusan (842 M)",
            "specs": [
                {
                    "label": "Arah Hadap Bangunan",
                    "value": "Timur Utama (Gerbang Timur)",
                    "icon_name": "compass"
                },
                {
                    "label": "Tinggi Bangunan Asli",
                    "value": "35,40 Meter (Sebelumnya 42 M)",
                    "icon_name": "landmark"
                }
            ]
        },
        {
            "section_type": "architecture_diagram",
            "title": "Tiga Ranah Kosmologi Buddha",
            "description": "Konsep struktur stupa berundak merepresentasikan perjalanan jiwa manusia menuju pencerahan mutlak. Terbagi menjadi tiga tingkatan sakral: Kamadhatu (dunia nafsu badaniah), Rupadhatu (dunia berwujud tanpa belenggu hawa nafsu), dan Arupadhatu (alam hampa tanpa rupa tempat kebebasan nirwana tercapai).",
            "diagram_image_url": "https://images.unsplash.com/photo-1590076215667-875d4ef2d7ee?q=80&w=1000&auto=format&fit=crop",
            "layers": [
                {
                    "layer_name": "Arupadhatu (Ranah Nir-Rupa)",
                    "explanation": "3 teras melingkar berisi 72 stupa berterawang mengelilingi 1 stupa induk utama."
                },
                {
                    "layer_name": "Rupadhatu (Ranah Berwujud)",
                    "explanation": "5 teras bujur sangkar dengan ribuan panel relief riwayat Sang Buddha."
                },
                {
                    "layer_name": "Kamadhatu (Ranah Hawa Nafsu)",
                    "explanation": "Kaki candi tersembunyi yang memuat 160 relief hukum sebab-akibat Karmawibhangga."
                }
            ]
        },
        {
            "section_type": "featured_list",
            "title": "Kekayaan Relief & Ragam Arca",
            "intro_text": "Borobudur memuat 2.672 panel relief naratif serta dekoratif dan 504 arca Buddha yang dipahat dengan keahlian batu luar biasa.",
            "featured_image_url": "https://images.unsplash.com/photo-1608889175123-8ee362201f81?q=80&w=800&auto=format&fit=crop",
            "items": [
                {
                    "title": "Relief Karmawibhangga",
                    "description": "Penggambaran hukum karma, sebab akibat moral manusia dalam pergaulan duniawi.",
                    "icon_name": "flame"
                },
                {
                    "title": "Kisah Lalitavistara",
                    "description": "Biografi kelahiran Pangeran Siddharta Gautama hingga mencapai pencerahan di bawah pohon Bodhi.",
                    "icon_name": "lotus"
                },
                {
                    "title": "Relief Jataka & Avadana",
                    "description": "Kisah-kisah penjelmaan luhur Bodhisattva dalam wujud hewan dan orang bijak.",
                    "icon_name": "scroll"
                },
                {
                    "title": "Mudra Lima Penjuru Mata Angin",
                    "description": "Sikap tangan arca melambangkan perlindungan (Abhaya), bumi sebagai saksi (Bhumisparsa), dan pemutaran roda dharma (Dharmacakra).",
                    "icon_name": "sparkles"
                }
            ]
        },
        {
            "section_type": "grid_stories",
            "title": "Kisah Kearifan Lokal Relief Borobudur",
            "intro_text": "Selain ajaran spiritual, dinding relief candi merekam detail peradaban Nusantara kuno, mulai dari flora fauna hingga armada pelayaran maritim.",
            "cards": [
                {
                    "title": "Kapal Borobudur",
                    "subtitle": "Kejayaan Bahari Nusantara",
                    "body": "Penggambaran kapal bercadik ganda membuktikan kepiawaian pelayaran nenek moyang melintasi Samudra Hindia.",
                    "icon_name": "compass"
                },
                {
                    "title": "Fabel Kura-kura & Angsa",
                    "subtitle": "Pelajaran Pengendalian Diri",
                    "body": "Kisah Jataka tentang kura-kura yang celaka karena tidak mampu menahan amarah dan perkataan saat terbang.",
                    "icon_name": "scroll"
                },
                {
                    "title": "Harmoni Musik Jawa Kuno",
                    "subtitle": "Warisan Seni Suara",
                    "body": "Relief musisi memainkan kendang, seruling bambu, lute, dan simbal pada upacara perayaan istana.",
                    "icon_name": "sparkles"
                },
                {
                    "title": "Pohon Hayat Kalpataru",
                    "subtitle": "Kesuburan & Kemakmuran",
                    "body": "Simbol pohon kahyangan yang dijaga makhluk setengah dewa Kinnara-Kinnari sebagai lambang kelestarian alam.",
                    "icon_name": "lotus"
                }
            ]
        },
        {
            "section_type": "timeline",
            "title": "Lini Masa Sejarah Borobudur",
            "events": [
                {
                    "year": "± 750 - 825 M",
                    "title": "Pembangunan Dimulai",
                    "description": "Raja Samaratungga dari Dinasti Syailendra memimpin peletakan batu fondasi dan pembangunan bertahap."
                },
                {
                    "year": "Abad ke-10 M",
                    "title": "Ditinggalkan Akibat Erupsi Merapi",
                    "description": "Pusat pemerintahan Mataram Kuno pindah ke Jawa Timur menyusul letusan dahsyat Gunung Merapi dan gempa."
                },
                {
                    "year": "1814 M",
                    "title": "Ditemukan Kembali oleh Raffles",
                    "description": "Sir Thomas Stamford Raffles memerintahkan H.C. Cornelius membersihkan semak belukar yang menutupi candi."
                },
                {
                    "year": "1973 - 1983 M",
                    "title": "Pemugaran Besar Bersama UNESCO",
                    "description": "Proyek raksasa pembongkaran dan penataan ulang batu candi dengan sistem drainase modern."
                },
                {
                    "year": "1991 M",
                    "title": "Penetapan Warisan Dunia UNESCO",
                    "description": "Resmi terdaftar sebagai Situs Warisan Dunia UNESCO (World Heritage Site) No. 592."
                }
            ]
        }
    ]'::jsonb
),
(
    'mendut',
    2,
    'Candi Mendut',
    'Wangsa Syailendra • Tahun 824 Masehi',
    'Mendut, Mungkid, Magelang, Jawa Tengah',
    'Candi Buddha megah yang menghadap barat laut, rumah bagi tiga arca agung berukuran raksasa dan relief fabel moral Jataka.',
    'https://images.unsplash.com/photo-1608889175123-8ee362201f81?q=80&w=1200&auto=format&fit=crop',
    '8 mnt audio',
    'https://oxfzvwebbbemmvrmmuxj.supabase.co/storage/v1/object/public/borobudur.glb/model-v1.glb',
    '[
        {
            "section_type": "history_quote",
            "title": "Titik Awal Ziarah Poros Imajiner",
            "intro_text": "Candi Mendut merupakan titik awal dari prosesi ziarah suci Waisak sebelum peziarah bergerak ke Candi Pawon lalu berakhir di puncak Candi Borobudur. Ketiganya berdiri tegak dalam satu garis lurus geografis.",
            "inscription_quote": "Venuvana — Kuil suci hutan bambu tempat kebajikan dilantunkan bagi kesejahteraan umat manusia.",
            "inscription_source": "Prasasti Karangtengah (824 M)",
            "specs": [
                {
                    "label": "Arah Hadap Bangunan",
                    "value": "Barat Daya (Menghadap Barat)",
                    "icon_name": "compass"
                },
                {
                    "label": "Tinggi Candi",
                    "value": "26,40 Meter di Atas Batur Tinggi",
                    "icon_name": "landmark"
                }
            ]
        },
        {
            "section_type": "featured_list",
            "title": "Tiga Arca Suci Ruang Utama (Cella)",
            "intro_text": "Di dalam bilik utama Candi Mendut tersimpan mahakarya seni pahat batu andesit berupa trimurti arca Buddha yang masih utuh dan terawat sempurna.",
            "featured_image_url": "https://images.unsplash.com/photo-1596402184320-417e7178b2cd?q=80&w=800&auto=format&fit=crop",
            "items": [
                {
                    "title": "Buddha Cakyamuni (Vairocana)",
                    "description": "Arca setinggi 3 meter duduk dalam sikap Pralambapadasana dengan mudra Dharmacakra memutar roda ajaran.",
                    "icon_name": "lotus"
                },
                {
                    "title": "Bodhisattva Avalokitesvara",
                    "description": "Berdiri di sisi kiri melambangkan belas kasih suci tak berbatas (karuna) memegang bunga teratai merah.",
                    "icon_name": "sparkles"
                },
                {
                    "title": "Bodhisattva Vajrapani",
                    "description": "Berdiri di sisi kanan melambangkan kekuatan spiritual dan pelindung para pencari kebenaran.",
                    "icon_name": "shield"
                }
            ]
        },
        {
            "section_type": "grid_stories",
            "title": "Relief Fabel Pancatantra & Moral Kebaikan",
            "intro_text": "Tangga masuk dan kaki candi dihiasi dengan relief kisah satwa jenaka yang sarat filosofi pendidikan budi pekerti anak manusia.",
            "cards": [
                {
                    "title": "Brahmana & Kepiting Penolong",
                    "subtitle": "Kebaikan Berbalas Keselamatan",
                    "body": "Kisah Brahmana yang menolong kepiting di sungai, yang kelak menyelamatkannya dari gigitan ular dan burung gagak.",
                    "icon_name": "scroll"
                },
                {
                    "title": "Angsa & Kura-kura Terbang",
                    "subtitle": "Bahaya Kehilangan Fokus",
                    "body": "Pengingat bahwa kesombongan dan mulut yang ceroboh akan meruntuhkan usaha keras yang sedang berjalan.",
                    "icon_name": "flame"
                }
            ]
        },
        {
            "section_type": "architecture_diagram",
            "title": "Denah Bilik Bujur Sangkar",
            "description": "Struktur Candi Mendut terdiri atas batur tinggi bersegi empat, dinding lorong langkan, dan atap piramida berjenjang yang dihiasi oleh stupa-stupa kecil berhias permata ratna.",
            "diagram_image_url": "https://images.unsplash.com/photo-1590076215667-875d4ef2d7ee?q=80&w=1000&auto=format&fit=crop",
            "layers": [
                {
                    "layer_name": "Kaki Candi (Upapitha)",
                    "explanation": "Batur setinggi 3,7 meter dengan dinding bermotif sulur gelung dan relief fabel."
                },
                {
                    "layer_name": "Tubuh Candi (Garbhagrha)",
                    "explanation": "Ruang sakral berdinding tebal tempat persemayaman ketiga arca utama."
                },
                {
                    "layer_name": "Kemuncak Atap",
                    "explanation": "Atap bersusun tiga dengan 48 stupa kecil dan stupa induk di puncak."
                }
            ]
        }
    ]'::jsonb
),
(
    'pawon',
    3,
    'Candi Pawon',
    'Trilogi Poros Spiritual • Abad 8-9 Masehi',
    'Brojonalan, Wanurejo, Borobudur, Magelang',
    'Titik simpul spiritual antara Candi Mendut dan Borobudur, dikenal sebagai tempat perabuan abu jenazah suci dan penyiapan batin.',
    'https://images.unsplash.com/photo-1590076215667-875d4ef2d7ee?q=80&w=1200&auto=format&fit=crop',
    '7 mnt audio',
    'https://oxfzvwebbbemmvrmmuxj.supabase.co/storage/v1/object/public/borobudur.glb/model-v1.glb',
    '[
        {
            "section_type": "history_quote",
            "title": "Brajanalan: Api Penyucian Hati",
            "intro_text": "Secara etimologi, nama Pawon berasal dari kata dasar Jawa Purwa (Pewawuhan) atau Per-awu-an yang bermakna tempat abu. Dalam prasasti kuno disebut pula Brajanalan (Sanskerta: Vajra-anala) yang mengartikan halilintar petir api suci penyucian jiwa.",
            "inscription_quote": "Upa-stupa Brajanalan — Tempat batin dibersihkan sebelum melangkah menuju puncak stupa mandala semesta.",
            "inscription_source": "Tradisi Lisan Mataram Kuno & Kajian Filologi",
            "specs": [
                {
                    "label": "Jarak ke Borobudur",
                    "value": "1.750 Meter Garis Lurus",
                    "icon_name": "compass"
                },
                {
                    "label": "Tinggi Bangunan",
                    "value": "12 Meter di Atas Batur Bujur Sangkar",
                    "icon_name": "landmark"
                }
            ]
        },
        {
            "section_type": "featured_list",
            "title": "Ornamen Simbolik Pohon Hayat & Kinnara",
            "intro_text": "Meskipun bertubuh ramping mungil, relief dinding Candi Pawon dipahat dengan kehalusan luar biasa menampilkan motif flora surgawi.",
            "featured_image_url": "https://images.unsplash.com/photo-1596402184320-417e7178b2cd?q=80&w=800&auto=format&fit=crop",
            "items": [
                {
                    "title": "Relief Pohon Kalpataru",
                    "description": "Pohon dewata pemenuh harapan diapit pundi-pundi uang koin (kinari) lambang kelimpahan rezeki lahir batin.",
                    "icon_name": "lotus"
                },
                {
                    "title": "Kinnara & Kinnari",
                    "description": "Makhluk mitologis berbadan burung berkepala manusia penjaga pohon kahyangan dalam mitologi Buddha.",
                    "icon_name": "sparkles"
                },
                {
                    "title": "Ventilasi Biku Bertapa",
                    "description": "Jendela berlubang kecil di dinding bilik untuk sirkulasi dupa wangi para rahib petapa masa lalu.",
                    "icon_name": "mountain"
                }
            ]
        },
        {
            "section_type": "timeline",
            "title": "Fase Temuan & Konservasi Poros Tiga Candi",
            "events": [
                {
                    "year": "Abad ke-8 M",
                    "title": "Pembangunan Selaras",
                    "description": "Didirikan sebagai bagian integral ritual Waisak yang menyambungkan Mendut - Pawon - Borobudur."
                },
                {
                    "year": "1897 - 1903 M",
                    "title": "Pemugaran Awal Belanda",
                    "description": "Restorasi arsitektur dipimpin oleh Brandes dan Van Erp setelah lama tertimbun tanah ladang."
                },
                {
                    "year": "Masa Kini",
                    "title": "Jalur Kirab Waisak Nasional",
                    "description": "Setiap perayaan Waisak, air suci Jumprit dan api abadi Mrapen disemayamkan sementara di Candi Pawon."
                }
            ]
        }
    ]'::jsonb
)
ON CONFLICT (id) DO UPDATE SET
    order_index = EXCLUDED.order_index,
    name = EXCLUDED.name,
    era = EXCLUDED.era,
    location = EXCLUDED.location,
    short_description = EXCLUDED.short_description,
    hero_image_url = EXCLUDED.hero_image_url,
    audio_duration = EXCLUDED.audio_duration,
    model_3d_url = EXCLUDED.model_3d_url,
    detail_sections = EXCLUDED.detail_sections;

-- 2. SEED DATA TABEL: missions
INSERT INTO public.missions (
    id,
    temple_id,
    title,
    description,
    target_count,
    xp_reward
) VALUES
(
    '11111111-1111-1111-1111-111111111111',
    'borobudur',
    'Misteri Relief Karmawibhangga',
    'Selesaikan penelusuran sejarah kaki Borobudur dan pelajari makna hukum sebab-akibat hingga tuntas.',
    1,
    150
),
(
    '22222222-2222-2222-2222-222222222222',
    'mendut',
    'Tiga Arca Keheningan Cella',
    'Selami makna ajaran Dharmacakra Mudra pada arca Buddha Cakyamuni di ruang utama candi.',
    1,
    120
),
(
    '33333333-3333-3333-3333-333333333333',
    'pawon',
    'Rahasia Pohon Hayat Kalpataru',
    'Temukan relief pohon kahyangan dan selesaikan bacaan penyucian jiwa Brajanalan.',
    1,
    100
)
ON CONFLICT (id) DO UPDATE SET
    temple_id = EXCLUDED.temple_id,
    title = EXCLUDED.title,
    description = EXCLUDED.description,
    target_count = EXCLUDED.target_count,
    xp_reward = EXCLUDED.xp_reward;
