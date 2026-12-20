// row1_main.js — Frames 01..10 (Row 1 at y = 140, x = 100 + i * 450)

function buildRow1Screens(page, y, reportProgress) {
  const frames = {};
  const X = (i) => 100 + i * 450;

  // 01 — Splash Screen
  {
    const s = mkScreen(page, '01 — Splash Screen', X(0), y, COL.splashBg, true);
    s.appendChild(mkRect(390, 844, { name: 'SplashBgImage', fills: imgPaint('borobudurbg', 'FILL'), opacity: 0.42, x: 0, y: 0 }));
    s.appendChild(mkRect(390, 844, {
      name: 'SplashScrim',
      fills: vGrad([
        { pos: 0, hex: '#1A1612', a: 0.85 },
        { pos: 0.48, hex: '#1A1612', a: 0.45 },
        { pos: 1, hex: '#1A1612', a: 0.92 }
      ]),
      x: 0,
      y: 0
    }));

    const center = mkFrame({
      name: 'SplashCenter',
      dir: 'VERTICAL',
      w: 320,
      x: 35,
      y: 280,
      gap: 14,
      primaryAlign: 'CENTER',
      counterAlign: 'CENTER',
      counterSizing: 'FIXED'
    });
    s.appendChild(center);

    const badge = mkFrame({
      name: 'SemarEmblem',
      w: 132,
      h: 132,
      cornerRadius: 66,
      fills: imgPaint('semarBadge', 'FIT'),
      strokes: solid(COL.borderSubtle, 0.5),
      strokeWeight: 1.5
    });
    addChild(center, badge);
    addChild(center, mkText('LakonApp', { font: 'lora', weight: 'bold', size: 30, color: COL.textPrimary, align: 'CENTER' }));
    addChild(center, mkText('Warisan Candi Jawa Tengah', { font: 'inter', weight: 'medium', size: 13, color: COL.textItalic, align: 'CENTER' }));

    // Subtle video/loading progress bar at bottom
    const loaderTrack = mkFrame({
      name: 'SplashLoader',
      w: 140,
      h: 4,
      x: 125,
      y: 774,
      cornerRadius: 2,
      fills: solid(COL.surfaceElevated)
    });
    loaderTrack.appendChild(mkRect(84, 4, { color: COL.goldFab, cornerRadius: 2, x: 0, y: 0 }));
    s.appendChild(loaderTrack);

    frames['01'] = s;
    reportProgress(1, '01 — Splash Screen');
  }

  // 02 — Login
  {
    const s = mkScreen(page, '02 — Login', X(1), y, '#494136', true);
    s.fills = vGrad([
      { pos: 0, hex: '#494136', a: 1 },
      { pos: 0.5, hex: '#423A30', a: 1 },
      { pos: 1, hex: '#3E362C', a: 1 }
    ]);

    const body = mkFrame({
      name: 'LoginBody',
      dir: 'VERTICAL',
      w: 390,
      h: 790,
      x: 0,
      y: 44,
      px: 24,
      pt: 12,
      pb: 24,
      gap: 16,
      primarySizing: 'FIXED',
      counterSizing: 'FIXED',
      counterAlign: 'CENTER'
    });
    s.appendChild(body);

    // Top bar with Close X
    const topRow = mkFrame({ dir: 'HORIZONTAL', h: 36, primarySizing: 'FIXED', counterSizing: 'FIXED', primaryAlign: 'MAX', counterAlign: 'CENTER' });
    addChild(body, topRow, { hSize: 'FILL' });
    const closeBtn = mkFrame({
      dir: 'HORIZONTAL', w: 34, h: 34, cornerRadius: 17,
      fills: solid('#383129', 0.65), strokes: solid('#D8CEBE', 0.25), strokeWeight: 1,
      primarySizing: 'FIXED', counterSizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
    });
    addChild(topRow, closeBtn);
    addChild(closeBtn, mkIcon('close', 16, '#D8CEBE'));

    // Emblem Cluster
    const cluster = mkFrame({ name: 'EmblemCluster', w: 230, h: 170 });
    addChild(body, cluster);

    // Left doc tile (#4D4437, border #675C4C, icon #17A368)
    const leftTile = mkFrame({
      name: 'LeftDocTile', dir: 'HORIZONTAL', w: 50, h: 50, x: 14, y: 58,
      cornerRadius: 14, fills: solid('#4D4437'), strokes: solid('#675C4C'), strokeWeight: 1.2,
      primarySizing: 'FIXED', counterSizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
    });
    addChild(leftTile, mkIcon('doc', 22, '#17A368'));
    cluster.appendChild(leftTile);

    // Right temple tile (#4B4236, border #665B4B, icon #B85E19)
    const rightTile = mkFrame({
      name: 'RightTempleTile', dir: 'HORIZONTAL', w: 50, h: 50, x: 166, y: 26,
      cornerRadius: 14, fills: solid('#4B4236'), strokes: solid('#665B4B'), strokeWeight: 1.2,
      primarySizing: 'FIXED', counterSizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
    });
    addChild(rightTile, mkIcon('temple', 22, '#B85E19'));
    cluster.appendChild(rightTile);

    // Stars
    const star1 = mkIcon('star', 16, '#E08B44');
    star1.x = 34; star1.y = 22;
    cluster.appendChild(star1);
    const star2 = mkIcon('star', 14, '#D99526');
    star2.x = 186; star2.y = 120;
    cluster.appendChild(star2);

    // Center Medali Semar
    const semar = mkFrame({
      name: 'SemarBadge', w: 124, h: 124, x: 53, y: 20, cornerRadius: 62,
      fills: imgPaint('semarBadge', 'FIT'),
      strokes: solid(COL.borderMedia, 0.55), strokeWeight: 1.5
    });
    cluster.appendChild(semar);

    // Bottom-right gold sparkle badge
    const sparkleBadge = mkFrame({
      name: 'SparkleBadge', dir: 'HORIZONTAL', w: 42, h: 42, x: 148, y: 108, cornerRadius: 14,
      fills: linearGrad('#F6C136', '#E59F17', 1, 1),
      primarySizing: 'FIXED', counterSizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
    });
    addChild(sparkleBadge, mkIcon('sparkle', 20, COL.inkDark));
    cluster.appendChild(sparkleBadge);

    // Titles & subtitle
    const copyCol = mkFrame({ dir: 'VERTICAL', gap: 8, counterAlign: 'CENTER' });
    addChild(body, copyCol, { hSize: 'FILL' });
    addChild(copyCol, mkText('LakonApp', { font: 'inter', weight: 'bold', size: 14, ls: 1.4, color: COL.textGoldBright, align: 'CENTER' }));
    addChild(copyCol, mkText('Jelajahi dengan Nyaman.', { font: 'lora', weight: 'semibold', size: 28, lh: 34, color: COL.textPrimary, align: 'CENTER', w: 320 }));
    addChild(copyCol, mkText('Buka gerbang 9 mahakarya candi, relief\ninteraktif & arsip 3D secara instan.', {
      font: 'inter', weight: 'regular', size: 13.5, lh: 20, color: COL.textItalic, align: 'CENTER', w: 320
    }));

    // Spacer
    addChild(body, mkFrame({ name: 'Spacer', h: 18 }), { hSize: 'FILL' });

    // Google CTA button (#3B82F6)
    const googleBtn = mkFrame({
      name: 'BtnGoogleLogin', dir: 'HORIZONTAL', h: 52, gap: 10, cornerRadius: 14,
      fills: solid(COL.googleBlue),
      primarySizing: 'FIXED', counterSizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
    });
    addChild(body, googleBtn, { hSize: 'FILL' });
    const gIconBox = mkFrame({
      dir: 'HORIZONTAL', w: 26, h: 26, cornerRadius: 13, fills: solid('#FFFFFF'),
      primarySizing: 'FIXED', counterSizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
    });
    addChild(googleBtn, gIconBox);
    addChild(gIconBox, mkIcon('google', 16, COL.googleBlue));
    addChild(googleBtn, mkText('Lanjutkan dengan Google', { font: 'inter', weight: 'semibold', size: 14.5, color: '#FFFFFF' }));

    // ATAU divider
    const orRow = mkFrame({ dir: 'HORIZONTAL', gap: 10, counterAlign: 'CENTER' });
    addChild(body, orRow, { hSize: 'FILL' });
    addChild(orRow, mkRect(120, 1, { color: COL.borderSubtle, opacity: 0.25 }), { hSize: 'FILL' });
    addChild(orRow, mkText('ATAU', { font: 'inter', weight: 'semibold', size: 11, ls: 1, color: COL.textMuted }));
    addChild(orRow, mkRect(120, 1, { color: COL.borderSubtle, opacity: 0.25 }), { hSize: 'FILL' });

    // Guest link button
    const guestBtn = mkFrame({
      name: 'BtnGuest', dir: 'HORIZONTAL', h: 48, gap: 6, cornerRadius: 14,
      fills: solid('#383129', 0.55), strokes: solid(COL.borderSubtle, 0.28), strokeWeight: 1,
      primarySizing: 'FIXED', counterSizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
    });
    addChild(body, guestBtn, { hSize: 'FILL' });
    addChild(guestBtn, mkText('Tetap sebagai Penjelajah Tamu', { font: 'inter', weight: 'semibold', size: 13.5, color: COL.textGoldSoft }));
    addChild(guestBtn, mkIcon('chevronRight', 16, COL.textGoldSoft));

    // Legal footer
    addChild(body, mkText('Dengan melanjutkan, kamu menyetujui Ketentuan Layanan dan Kebijakan Privasi LakonApp.', {
      font: 'inter', weight: 'regular', size: 11.5, lh: 17, color: COL.textMuted, align: 'CENTER', w: 320
    }));

    frames['02'] = s;
    reportProgress(2, '02 — Login');
  }

  // 03 — Beranda (Atas · Hero, Streak & Peta)
  {
    const s = mkScreen(page, '03 — Beranda (Atas · Hero, Streak & Peta)', X(2), y, COL.canvas, true);
    const body = mkFrame({
      name: 'HomeTopBody', dir: 'VERTICAL', w: 390, x: 0, y: 44, px: 20, pt: 8, pb: 100, gap: 14,
      counterSizing: 'FIXED'
    });
    s.appendChild(body);

    addTopHeader(body, 'Beranda', '0/9');

    // Hero Banner
    const hero = mkFrame({
      name: 'HeroBanner', w: 350, h: 174, cornerRadius: 20, clipsContent: true,
      fills: imgPaint('borobudurbg', 'FILL'),
      strokes: solid(COL.borderMedia, 0.35), strokeWeight: 1
    });
    addChild(body, hero);
    hero.appendChild(mkRect(350, 174, {
      name: 'HeroScrim',
      fills: vGrad([
        { pos: 0, hex: '#1B1612', a: 0.25 },
        { pos: 0.55, hex: '#1B1612', a: 0.65 },
        { pos: 1, hex: '#1B1612', a: 0.92 }
      ]),
      x: 0, y: 0
    }));
    const locPill = mkFrame({
      dir: 'HORIZONTAL', px: 10, py: 4, x: 16, y: 14, cornerRadius: 12,
      fills: solid(COL.darkWell, 0.72), strokes: solid(COL.borderSubtle, 0.35), strokeWeight: 1
    });
    addChild(locPill, mkText('Jawa Tengah', { font: 'inter', weight: 'semibold', size: 11, color: COL.textGoldBadge }));
    hero.appendChild(locPill);

    hero.appendChild(mkText('WELCOME TO THE', { font: 'inter', weight: 'bold', size: 10.5, ls: 1.4, color: COL.textEyebrow, x: 16, y: 98 }));
    hero.appendChild(mkText('LakonApp', { font: 'lora', weight: 'bold', size: 28, color: COL.textPrimary, x: 16, y: 114 }));
    hero.appendChild(mkText('Jelajahi keagungan 9 candi bersejarah & relief nusantara', {
      font: 'inter', weight: 'regular', size: 11.5, color: COL.textHeroSub, x: 16, y: 148
    }));

    // Streak Banner Card (_buildStreakBannerCard)
    const streakCard = mkFrame({
      name: 'StreakBannerCard', dir: 'HORIZONTAL', pad: 14, gap: 12, cornerRadius: 16,
      fills: solid(COL.surface), strokes: solid(COL.borderSubtle, 0.22), strokeWeight: 1,
      counterAlign: 'CENTER'
    });
    addChild(body, streakCard, { hSize: 'FILL' });
    const flameWell = mkFrame({
      dir: 'HORIZONTAL', w: 42, h: 42, cornerRadius: 12, fills: solid(COL.darkWell),
      strokes: solid(COL.borderSubtle, 0.25), strokeWeight: 1,
      primarySizing: 'FIXED', counterSizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
    });
    addChild(streakCard, flameWell);
    addChild(flameWell, mkIcon('flame', 20, COL.textCounter));

    const streakCopy = mkFrame({ dir: 'VERTICAL', gap: 2 });
    addChild(streakCard, streakCopy, { hSize: 'FILL' });
    addChild(streakCopy, mkText('Api Belum Menyala', { font: 'inter', weight: 'semibold', size: 13.5, color: COL.textPrimary }));
    addChild(streakCopy, mkText('Selesaikan puzzle harian untuk menyalakan api', { font: 'inter', weight: 'regular', size: 11.5, color: COL.textMuted, w: 200 }));

    const dayPill = mkFrame({
      dir: 'HORIZONTAL', px: 10, py: 5, cornerRadius: 12, fills: solid(COL.pill),
      strokes: solid(COL.borderSubtle, 0.2), strokeWeight: 1
    });
    addChild(streakCard, dayPill);
    addChild(dayPill, mkText('0 Hari', { font: 'inter', weight: 'bold', size: 11.5, color: COL.textMuted }));

    // Temple Map Card (PETA 9 CANDI)
    const mapCard = mkFrame({
      name: 'TempleMapCard', dir: 'VERTICAL', pad: 14, gap: 10, cornerRadius: 18,
      fills: solid(COL.surface), strokes: solid(COL.borderSubtle, 0.25), strokeWeight: 1
    });
    addChild(body, mapCard, { hSize: 'FILL' });

    const mapHead = mkFrame({ dir: 'HORIZONTAL', primaryAlign: 'SPACE_BETWEEN', counterAlign: 'CENTER' });
    addChild(mapCard, mapHead, { hSize: 'FILL' });
    addChild(mapHead, mkText('PETA 9 CANDI', { font: 'inter', weight: 'bold', size: 11, ls: 1, color: COL.textEyebrow }));
    const zoomBtn = mkFrame({
      dir: 'HORIZONTAL', gap: 5, px: 10, py: 5, cornerRadius: 12,
      fills: solid(COL.pill), strokes: solid(COL.borderSubtle, 0.35), strokeWeight: 1, counterAlign: 'CENTER'
    });
    addChild(mapHead, zoomBtn);
    addChild(zoomBtn, mkIcon('expand', 12, COL.textGoldSoft));
    addChild(zoomBtn, mkText('Perbesar', { font: 'inter', weight: 'semibold', size: 11, color: COL.textGoldSoft }));

    const mapImg = mkFrame({
      name: 'PetaImage', w: 322, h: 176, cornerRadius: 12, clipsContent: true,
      fills: imgPaint('peta', 'FILL'),
      strokes: solid(COL.borderMedia, 0.35), strokeWeight: 1
    });
    addChild(mapCard, mapImg);
    addChild(mapCard, mkText('Persebaran 9 Candi Klasik di Wilayah Jawa Tengah & Yogyakarta', {
      font: 'inter', weight: 'regular', size: 11.5, color: COL.textMuted, w: 320
    }));

    addBottomNav(s, 'beranda', false);
    frames['03'] = s;
    reportProgress(3, '03 — Beranda (Atas · Hero, Streak & Peta)');
  }

  // 04 — Beranda (Bawah · Showcase & Puzzle)
  {
    const s = mkScreen(page, '04 — Beranda (Bawah · Showcase & Puzzle)', X(3), y, COL.canvas, true);
    const body = mkFrame({
      name: 'HomeBottomBody', dir: 'VERTICAL', w: 390, x: 0, y: 44, px: 20, pt: 10, pb: 100, gap: 14,
      counterSizing: 'FIXED'
    });
    s.appendChild(body);

    // Showcase Card (WARISAN NUSANTARA)
    const showCard = mkFrame({
      name: 'ShowcaseCard', dir: 'VERTICAL', pad: 14, gap: 12, cornerRadius: 18,
      fills: solid(COL.surface), strokes: solid(COL.borderSubtle, 0.25), strokeWeight: 1
    });
    addChild(body, showCard, { hSize: 'FILL' });

    const showHead = mkFrame({ dir: 'HORIZONTAL', primaryAlign: 'SPACE_BETWEEN', counterAlign: 'CENTER' });
    addChild(showCard, showHead, { hSize: 'FILL' });
    addChild(showHead, mkText('WARISAN NUSANTARA', { font: 'inter', weight: 'bold', size: 11, ls: 1, color: COL.textEyebrow }));
    addChild(showHead, mkText('01 / 09', { font: 'inter', weight: 'semibold', size: 12, color: COL.textCounter }));

    const mediaBox = mkFrame({
      name: 'ShowcaseMedia', w: 322, h: 170, cornerRadius: 14, clipsContent: true,
      fills: imgPaint('borobudurbg', 'FILL'), strokes: solid(COL.borderMedia, 0.3), strokeWeight: 1
    });
    addChild(showCard, mediaBox);
    mediaBox.appendChild(mkRect(322, 170, {
      fills: vGrad([
        { pos: 0, hex: '#1B1612', a: 0.1 },
        { pos: 0.65, hex: '#1B1612', a: 0.55 },
        { pos: 1, hex: '#1B1612', a: 0.92 }
      ]),
      x: 0, y: 0
    }));

    // Left / Right Carousel Arrows
    const arrL = mkFrame({
      dir: 'HORIZONTAL', w: 32, h: 32, x: 10, y: 69, cornerRadius: 16,
      fills: solid(COL.darkWell, 0.78), strokes: solid(COL.borderSubtle, 0.45), strokeWeight: 1,
      primarySizing: 'FIXED', counterSizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
    });
    addChild(arrL, mkIcon('chevronLeft', 15, COL.textGoldSoft));
    mediaBox.appendChild(arrL);

    const arrR = mkFrame({
      dir: 'HORIZONTAL', w: 32, h: 32, x: 280, y: 69, cornerRadius: 16,
      fills: solid(COL.darkWell, 0.78), strokes: solid(COL.borderSubtle, 0.45), strokeWeight: 1,
      primarySizing: 'FIXED', counterSizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
    });
    addChild(arrR, mkIcon('chevronRight', 15, COL.textGoldSoft));
    mediaBox.appendChild(arrR);

    mediaBox.appendChild(mkText('Candi Borobudur', { font: 'lora', weight: 'semibold', size: 20, color: COL.textPrimary, x: 14, y: 118 }));
    mediaBox.appendChild(mkText('Magelang, Jawa Tengah · Abad VIII–IX', { font: 'inter', weight: 'regular', size: 11.5, color: COL.textGoldSoft, x: 14, y: 144 }));

    // 2 Editorial Feature Cards: Budaya & Sejarah
    const featRow = mkFrame({ dir: 'HORIZONTAL', gap: 10 });
    addChild(showCard, featRow, { hSize: 'FILL' });

    const featItems = [
      { label: 'Budaya', sub: 'Filosofi & Relief', icon: 'culture' },
      { label: 'Sejarah', sub: 'Dinasti & Kronik', icon: 'book' }
    ];
    for (let i = 0; i < featItems.length; i++) {
      const fi = featItems[i];
      const fc = mkFrame({
        dir: 'VERTICAL', h: 86, pad: 12, gap: 6, cornerRadius: 14,
        fills: solid(COL.surfaceElevated), strokes: solid(COL.borderSubtle, 0.25), strokeWeight: 1,
        primarySizing: 'FIXED', primaryAlign: 'SPACE_BETWEEN'
      });
      addChild(featRow, fc, { hSize: 'FILL' });
      addChild(fc, mkIcon(fi.icon, 18, COL.textGoldBright));
      addChild(fc, mkText(fi.label, { font: 'lora', weight: 'semibold', size: 15, color: COL.textPrimary }));
      addChild(fc, mkText(fi.sub, { font: 'inter', weight: 'regular', size: 11, color: COL.textMuted }));
    }

    // Daily Puzzle Card (_buildDailyPuzzleCard)
    const puzCard = mkFrame({
      name: 'DailyPuzzleCard', dir: 'VERTICAL', pad: 14, gap: 12, cornerRadius: 18,
      fills: solid(COL.surface), strokes: solid(COL.borderSubtle, 0.35), strokeWeight: 1
    });
    addChild(body, puzCard, { hSize: 'FILL' });

    const puzTop = mkFrame({ dir: 'HORIZONTAL', primaryAlign: 'SPACE_BETWEEN', counterAlign: 'CENTER' });
    addChild(puzCard, puzTop, { hSize: 'FILL' });
    const puzBadge = mkFrame({
      dir: 'HORIZONTAL', gap: 5, px: 9, py: 4, cornerRadius: 10,
      fills: solid(COL.darkWell), strokes: solid(COL.goldFab, 0.5), strokeWeight: 1, counterAlign: 'CENTER'
    });
    addChild(puzTop, puzBadge);
    addChild(puzBadge, mkIcon('puzzle', 12, COL.textGoldBright));
    addChild(puzBadge, mkText('PUZZLE', { font: 'inter', weight: 'bold', size: 10.5, ls: 0.8, color: COL.textGoldBright }));
    addChild(puzTop, mkText('+50 Poin Harian', { font: 'inter', weight: 'semibold', size: 11, color: COL.textGoldSoft }));

    const puzMain = mkFrame({ dir: 'HORIZONTAL', gap: 12, counterAlign: 'CENTER' });
    addChild(puzCard, puzMain, { hSize: 'FILL' });
    addChild(puzMain, mkFrame({
      name: 'PuzzleThumb', w: 60, h: 60, cornerRadius: 12,
      fills: imgPaint('borobudurbg', 'FILL'), strokes: solid(COL.borderMedia, 0.35), strokeWeight: 1
    }));
    const puzCopy = mkFrame({ dir: 'VERTICAL', gap: 4 });
    addChild(puzMain, puzCopy, { hSize: 'FILL' });
    addChild(puzCopy, mkText('Puzzle Foto Candi 4×4', { font: 'lora', weight: 'semibold', size: 15.5, color: COL.textPrimary }));
    addChild(puzCopy, mkText('Pilih candi favoritmu, susun 16 keping dalam 01:30, dan kumpulkan poin.', {
      font: 'inter', weight: 'regular', size: 11.5, lh: 16, color: COL.textMuted, w: 175
    }));
    const playBtn = mkFrame({
      dir: 'HORIZONTAL', px: 16, py: 10, cornerRadius: 12, fills: solid(COL.goldFab),
      primaryAlign: 'CENTER', counterAlign: 'CENTER'
    });
    addChild(puzMain, playBtn);
    addChild(playBtn, mkText('Main', { font: 'inter', weight: 'bold', size: 13, color: COL.textOnGold }));

    addBottomNav(s, 'beranda', false);
    frames['04'] = s;
    reportProgress(4, '04 — Beranda (Bawah · Showcase & Puzzle)');
  }

  // 05 — Jelajah 3D
  {
    const s = mkScreen(page, '05 — Jelajah 3D', X(4), y, COL.jelajahBg, true);
    const body = mkFrame({
      name: 'JelajahBody', dir: 'VERTICAL', w: 390, x: 0, y: 44, px: 20, pt: 10, pb: 96, gap: 12,
      counterSizing: 'FIXED'
    });
    s.appendChild(body);

    addChild(body, mkText('Sembilan candi.\nBanyak cerita.', {
      font: 'lora', weight: 'semibold', size: 25, lh: 31, color: COL.textPrimary, w: 350
    }));
    addChild(body, mkText('Pilih candi untuk melihat pratinjau 3D dan membaca sejarahnya.', {
      font: 'inter', weight: 'regular', size: 12.5, lh: 18, color: COL.textMuted, w: 350
    }));

    // Search bar
    const searchBar = mkFrame({
      name: 'SearchBar', dir: 'HORIZONTAL', h: 44, px: 14, gap: 10, cornerRadius: 14,
      fills: solid(COL.surface), strokes: solid(COL.borderSubtle, 0.25), strokeWeight: 1,
      primarySizing: 'FIXED', counterAlign: 'CENTER'
    });
    addChild(body, searchBar, { hSize: 'FILL' });
    addChild(searchBar, mkIcon('search', 17, COL.textMuted));
    addChild(searchBar, mkText('Cari nama candi', { font: 'inter', weight: 'regular', size: 13, color: COL.textCounter }));

    const listData = [
      { key: '3d_borobudur', title: 'Candi Borobudur', meta: 'Magelang · Abad VIII', badge: 'Model 3D' },
      { key: '3d_prambanan', title: 'Candi Prambanan', meta: 'Sleman / Klaten · Abad IX', badge: 'Isometrik' },
      { key: '3d_mendut', title: 'Candi Mendut', meta: 'Magelang · Abad IX', badge: 'Isometrik' },
      { key: '3d_pawon', title: 'Candi Pawon', meta: 'Magelang · Abad IX', badge: 'Isometrik' },
      { key: '3d_gedong_songo', title: 'Candi Gedong Songo', meta: 'Semarang · Abad VIII', badge: 'Isometrik' }
    ];

    for (let i = 0; i < listData.length; i++) {
      const item = listData[i];
      const card = mkFrame({
        name: 'Candi3DCard/' + item.title, dir: 'HORIZONTAL', pad: 10, gap: 12, cornerRadius: 16,
        fills: solid(COL.jelajahCard), strokes: solid(COL.borderSubtle, 0.2), strokeWeight: 1,
        counterAlign: 'CENTER'
      });
      addChild(body, card, { hSize: 'FILL' });
      addChild(card, mkFrame({
        w: 58, h: 58, cornerRadius: 12, fills: imgPaint(item.key, 'FIT'),
        strokes: solid(COL.borderMedia, 0.25), strokeWeight: 1
      }));
      const col = mkFrame({ dir: 'VERTICAL', gap: 4 });
      addChild(card, col, { hSize: 'FILL' });
      addChild(col, mkText(item.title, { font: 'lora', weight: 'semibold', size: 15, color: COL.textPrimary }));
      addChild(col, mkText(item.meta, { font: 'inter', weight: 'regular', size: 11.5, color: COL.textMuted }));
      const tag = mkFrame({
        dir: 'HORIZONTAL', px: 8, py: 4, cornerRadius: 10,
        fills: solid(i === 0 ? COL.goldFab : COL.pill)
      });
      addChild(card, tag);
      addChild(tag, mkText(item.badge, {
        font: 'inter', weight: 'semibold', size: 10.5,
        color: i === 0 ? COL.textOnGold : COL.textGoldSoft
      }));
    }

    // Bottom CTA: Uji pengetahuan sembilan candi →
    const cta = mkFrame({
      name: 'BtnKuisCTA', dir: 'HORIZONTAL', h: 44, px: 16, gap: 8, cornerRadius: 14,
      fills: solid(COL.goldCta), primarySizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
    });
    addChild(body, cta, { hSize: 'FILL' });
    addChild(cta, mkText('Uji pengetahuan sembilan candi →', { font: 'inter', weight: 'bold', size: 13, color: COL.textOnGold }));

    addBottomNav(s, 'jelajah', false);
    frames['05'] = s;
    reportProgress(5, '05 — Jelajah 3D');
  }

  // 06 — Detail Candi: Sejarah
  {
    const s = mkScreen(page, '06 — Detail Candi: Sejarah', X(5), y, COL.jelajahBg, true);
    const body = mkFrame({
      name: 'MonographSejarahBody', dir: 'VERTICAL', w: 390, x: 0, y: 44, px: 20, pt: 8, pb: 24, gap: 12,
      counterSizing: 'FIXED'
    });
    s.appendChild(body);

    addSubHeaderBar(body, 'Candi Borobudur', '50% Dibaca');

    // Reading progress bar
    const progTrack = mkFrame({ name: 'ReadingProgress', h: 5, cornerRadius: 3, fills: solid(COL.surface) });
    addChild(body, progTrack, { hSize: 'FILL' });
    progTrack.appendChild(mkRect(175, 5, { color: COL.readingGold, cornerRadius: 3, x: 0, y: 0 }));

    // Tab toggle: Sejarah | Budaya
    const tabs = mkFrame({
      name: 'TabToggle', dir: 'HORIZONTAL', pad: 4, gap: 4, cornerRadius: 14, fills: solid(COL.surface)
    });
    addChild(body, tabs, { hSize: 'FILL' });
    const tSej = mkFrame({ dir: 'HORIZONTAL', h: 36, cornerRadius: 11, fills: solid(COL.goldCta), primarySizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER' });
    addChild(tabs, tSej, { hSize: 'FILL' });
    addChild(tSej, mkText('Sejarah', { font: 'inter', weight: 'bold', size: 13, color: COL.textOnGold }));
    const tBud = mkFrame({ dir: 'HORIZONTAL', h: 36, cornerRadius: 11, fills: [], primarySizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER' });
    addChild(tabs, tBud, { hSize: 'FILL' });
    addChild(tBud, mkText('Budaya', { font: 'inter', weight: 'semibold', size: 13, color: COL.textMuted }));

    // Hero card
    const hero = mkFrame({
      name: 'MonographHero', w: 350, h: 170, cornerRadius: 18, clipsContent: true,
      fills: imgPaint('borobudurbg', 'FILL'), strokes: solid(COL.borderMedia, 0.35), strokeWeight: 1
    });
    addChild(body, hero);
    hero.appendChild(mkRect(350, 170, {
      fills: vGrad([{ pos: 0, hex: '#1B1612', a: 0.2 }, { pos: 1, hex: '#1B1612', a: 0.9 }]),
      x: 0, y: 0
    }));
    const unesco = mkFrame({
      dir: 'HORIZONTAL', px: 9, py: 4, x: 14, y: 14, cornerRadius: 8, fills: solid(COL.goldFab)
    });
    addChild(unesco, mkText('UNESCO #592', { font: 'inter', weight: 'bold', size: 10.5, color: COL.textOnGold }));
    hero.appendChild(unesco);
    hero.appendChild(mkText('Candi Borobudur', { font: 'lora', weight: 'bold', size: 22, color: COL.textPrimary, x: 14, y: 112 }));
    hero.appendChild(mkText('Magelang, Jawa Tengah · Dibangun Abad VIII–IX', { font: 'inter', weight: 'regular', size: 11.5, color: COL.textGoldSoft, x: 14, y: 140 }));

    // Dynasty Card (#3B332C)
    const dynCard = mkFrame({
      name: 'DynastyCard', dir: 'VERTICAL', pad: 14, gap: 8, cornerRadius: 16,
      fills: solid(COL.dynastyCard), strokes: solid(COL.borderSubtle, 0.25), strokeWeight: 1
    });
    addChild(body, dynCard, { hSize: 'FILL' });
    addChild(dynCard, mkText('DINASTI SYAILENDRA', { font: 'inter', weight: 'bold', size: 10.5, ls: 1, color: COL.textEyebrow }));
    addChild(dynCard, mkText('Puncak Kejayaan Arsitektur Mataram Kuno', { font: 'lora', weight: 'semibold', size: 16, color: COL.textPrimary }));
    addChild(dynCard, mkText('Dibangun sekitar tahun 775–825 M pada masa Raja Samaratungga dari Wangsa Syailendra sebagai monumen suci Buddha Mahayana terbesar di dunia.', {
      font: 'inter', weight: 'regular', size: 12.5, lh: 18.5, color: COL.textYear, w: 320
    }));

    // Narrative card
    const narCard = mkFrame({
      name: 'NarrativeCard', dir: 'VERTICAL', pad: 14, gap: 8, cornerRadius: 16,
      fills: solid(COL.jelajahCard), strokes: solid(COL.borderSubtle, 0.2), strokeWeight: 1
    });
    addChild(body, narCard, { hSize: 'FILL' });
    addChild(narCard, mkText('STRUKTUR & KRONIK PENEMUAN KEMBALI', { font: 'inter', weight: 'bold', size: 10.5, ls: 0.9, color: COL.textGoldBright }));
    addChild(narCard, mkText('Tersusun dari 2 juta balok batu andesit vulkanik dengan teknik sambungan batu saling kunci tanpa adukan semen. Dipugar besar-besaran pada 1973–1983 bersama UNESCO.', {
      font: 'inter', weight: 'regular', size: 12.5, lh: 18.5, color: COL.textPrimary, w: 320
    }));

    frames['06'] = s;
    reportProgress(6, '06 — Detail Candi: Sejarah');
  }

  // 07 — Detail Candi: Budaya
  {
    const s = mkScreen(page, '07 — Detail Candi: Budaya', X(6), y, COL.jelajahBg, true);
    const body = mkFrame({
      name: 'MonographBudayaBody', dir: 'VERTICAL', w: 390, x: 0, y: 44, px: 20, pt: 8, pb: 24, gap: 12,
      counterSizing: 'FIXED'
    });
    s.appendChild(body);

    addSubHeaderBar(body, 'Candi Borobudur', '100% Tuntas');

    const progTrack = mkFrame({ h: 5, cornerRadius: 3, fills: solid(COL.readingGold) });
    addChild(body, progTrack, { hSize: 'FILL' });

    const tabs = mkFrame({ dir: 'HORIZONTAL', pad: 4, gap: 4, cornerRadius: 14, fills: solid(COL.surface) });
    addChild(body, tabs, { hSize: 'FILL' });
    const tSej = mkFrame({ dir: 'HORIZONTAL', h: 36, cornerRadius: 11, fills: [], primarySizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER' });
    addChild(tabs, tSej, { hSize: 'FILL' });
    addChild(tSej, mkText('Sejarah', { font: 'inter', weight: 'semibold', size: 13, color: COL.textMuted }));
    const tBud = mkFrame({ dir: 'HORIZONTAL', h: 36, cornerRadius: 11, fills: solid(COL.goldCta), primarySizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER' });
    addChild(tabs, tBud, { hSize: 'FILL' });
    addChild(tBud, mkText('Budaya', { font: 'inter', weight: 'bold', size: 13, color: COL.textOnGold }));

    const hero = mkFrame({
      w: 350, h: 144, cornerRadius: 18, clipsContent: true,
      fills: imgPaint('borobudurB', 'FILL'), strokes: solid(COL.borderMedia, 0.35), strokeWeight: 1
    });
    addChild(body, hero);
    hero.appendChild(mkRect(350, 144, {
      fills: vGrad([{ pos: 0, hex: '#1B1612', a: 0.25 }, { pos: 1, hex: '#1B1612', a: 0.9 }]),
      x: 0, y: 0
    }));
    hero.appendChild(mkText('KOSMOLOGI BUDDHA MAHAYANA', { font: 'inter', weight: 'bold', size: 10.5, ls: 1, color: COL.textGoldBright, x: 14, y: 86 }));
    hero.appendChild(mkText('Tiga Ranah Spiritual Mandala', { font: 'lora', weight: 'semibold', size: 19, color: COL.textPrimary, x: 14, y: 106 }));

    const layers = [
      { tier: 'TINGKAT PUNCAK', title: 'Arupadhatu — Alam Tanpa Wujud', desc: 'Tiga teras melingkar dengan 72 stupa berlubang mengelilingi stupa induk.' },
      { tier: 'TINGKAT TENGAH', title: 'Rupadhatu — Alam Berwujud', desc: 'Empat lorong persegi berisi 1.460 panel relief kisah Lalitavistara & Gandavyuha.' },
      { tier: 'TINGKAT DASAR', title: 'Kamadhatu — Alam Hawa Nafsu', desc: 'Kaki candi dengan 160 panel relief hukum sebab-akibat Karmawibhangga.' }
    ];
    for (let i = 0; i < layers.length; i++) {
      const l = layers[i];
      const card = mkFrame({
        dir: 'VERTICAL', pad: 12, gap: 4, cornerRadius: 14,
        fills: solid(COL.jelajahCard), strokes: solid(COL.borderSubtle, 0.25), strokeWeight: 1
      });
      addChild(body, card, { hSize: 'FILL' });
      addChild(card, mkText(l.tier, { font: 'inter', weight: 'bold', size: 10, ls: 0.9, color: COL.textEyebrow }));
      addChild(card, mkText(l.title, { font: 'lora', weight: 'semibold', size: 14.5, color: COL.textGoldTitle }));
      addChild(card, mkText(l.desc, { font: 'inter', weight: 'regular', size: 12, lh: 17, color: COL.textYear, w: 324 }));
    }

    frames['07'] = s;
    reportProgress(7, '07 — Detail Candi: Budaya');
  }

  // 08 — Tampilan 3D Candi (GLB Aktif)
  {
    const s = mkScreen(page, '08 — Tampilan 3D Candi (GLB Aktif)', X(7), y, '#332D28', true);
    s.fills = vGrad([
      { pos: 0, hex: '#332D28', a: 1 },
      { pos: 0.5, hex: '#40382F', a: 1 },
      { pos: 1, hex: '#2A241F', a: 1 }
    ]);

    // Top bar
    const topBar = mkFrame({
      dir: 'HORIZONTAL', w: 350, h: 40, x: 20, y: 54,
      primarySizing: 'FIXED', counterSizing: 'FIXED', primaryAlign: 'SPACE_BETWEEN', counterAlign: 'CENTER'
    });
    s.appendChild(topBar);
    const back = mkFrame({
      dir: 'HORIZONTAL', w: 36, h: 36, cornerRadius: 18,
      fills: solid(COL.darkWell, 0.72), strokes: solid(COL.borderSubtle, 0.35), strokeWeight: 1,
      primarySizing: 'FIXED', counterSizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
    });
    addChild(topBar, back);
    addChild(back, mkIcon('back', 18, COL.textPrimary));

    const pill = mkFrame({
      dir: 'HORIZONTAL', gap: 6, px: 12, py: 6, cornerRadius: 16,
      fills: solid(COL.goldFab), counterAlign: 'CENTER'
    });
    addChild(topBar, pill);
    addChild(pill, mkIcon('cube', 14, COL.textOnGold));
    addChild(pill, mkText('Model 3D', { font: 'inter', weight: 'bold', size: 12, color: COL.textOnGold }));

    // 360 orbit ring + 3D model thumb
    s.appendChild(mkEllipse(290, 82, {
      fills: [], strokes: solid(COL.goldFab, 0.35), strokeWeight: 1.4, x: 50, y: 368
    }));
    s.appendChild(mkRect(268, 250, {
      name: 'Borobudur3DModel', fills: imgPaint('3d_borobudur', 'FIT'), x: 61, y: 158
    }));

    const hintPill = mkFrame({
      dir: 'HORIZONTAL', px: 14, py: 7, x: 54, y: 472, cornerRadius: 16,
      fills: solid(COL.darkWell, 0.78), strokes: solid(COL.borderSubtle, 0.28), strokeWeight: 1
    });
    addChild(hintPill, mkText('Geser untuk memutar 360° • Cubit untuk zoom', { font: 'inter', weight: 'medium', size: 11.5, color: COL.textGoldSoft }));
    s.appendChild(hintPill);

    // Bottom sheet panel (#2B251F)
    const sheet = mkFrame({
      name: 'BottomInfoSheet', dir: 'VERTICAL', w: 390, h: 274, x: 0, y: 570,
      topLeftRadius: 24, topRightRadius: 24, px: 22, pt: 16, pb: 26, gap: 10,
      fills: solid(COL.iconWell), strokes: solid(COL.borderSubtle, 0.25), strokeWeight: 1,
      primarySizing: 'FIXED', counterSizing: 'FIXED'
    });
    s.appendChild(sheet);
    addChild(sheet, mkRect(40, 4, { color: COL.borderSubtle, opacity: 0.35, cornerRadius: 2 }));
    addChild(sheet, mkText('01 • MAGELANG', { font: 'inter', weight: 'bold', size: 11, ls: 1, color: COL.textEyebrow }));
    addChild(sheet, mkText('Candi Borobudur', { font: 'lora', weight: 'semibold', size: 22, color: COL.textPrimary }));
    addChild(sheet, mkText('Monumen Buddha Mahayana dengan 9 teras mandala, 72 stupa berlubang, dan lebih dari 2.600 panel relief kisah suci.', {
      font: 'inter', weight: 'regular', size: 12.5, lh: 18, color: COL.textMuted, w: 346
    }));
    const readBtn = mkFrame({
      dir: 'HORIZONTAL', h: 48, gap: 8, cornerRadius: 14, fills: solid(COL.goldFab),
      primarySizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
    });
    addChild(sheet, readBtn, { hSize: 'FILL' });
    addChild(readBtn, mkIcon('book', 17, COL.textOnGold));
    addChild(readBtn, mkText('Baca Sejarah Lengkap', { font: 'inter', weight: 'bold', size: 14, color: COL.textOnGold }));

    frames['08'] = s;
    reportProgress(8, '08 — Tampilan 3D Candi (GLB Aktif)');
  }

  // 09 — Tampilan 3D Candi (Pratinjau Isometrik)
  {
    const s = mkScreen(page, '09 — Tampilan 3D Candi (Pratinjau Isometrik)', X(8), y, '#332D28', true);
    s.fills = vGrad([
      { pos: 0, hex: '#332D28', a: 1 },
      { pos: 0.5, hex: '#40382F', a: 1 },
      { pos: 1, hex: '#2A241F', a: 1 }
    ]);

    const topBar = mkFrame({
      dir: 'HORIZONTAL', w: 350, h: 40, x: 20, y: 54,
      primarySizing: 'FIXED', counterSizing: 'FIXED', primaryAlign: 'SPACE_BETWEEN', counterAlign: 'CENTER'
    });
    s.appendChild(topBar);
    const back = mkFrame({
      dir: 'HORIZONTAL', w: 36, h: 36, cornerRadius: 18,
      fills: solid(COL.darkWell, 0.72), strokes: solid(COL.borderSubtle, 0.35), strokeWeight: 1,
      primarySizing: 'FIXED', counterSizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
    });
    addChild(topBar, back);
    addChild(back, mkIcon('back', 18, COL.textPrimary));

    const pill = mkFrame({
      dir: 'HORIZONTAL', gap: 6, px: 12, py: 6, cornerRadius: 16,
      fills: solid(COL.pill), strokes: solid(COL.borderSubtle, 0.35), strokeWeight: 1, counterAlign: 'CENTER'
    });
    addChild(topBar, pill);
    addChild(pill, mkIcon('cube', 14, COL.textGoldBright));
    addChild(pill, mkText('Pratinjau Arsitektur 3D', { font: 'inter', weight: 'semibold', size: 12, color: COL.textGoldBadge }));

    // 200x200 #28231E centered isometric card
    const isoCard = mkFrame({
      name: 'IsometricCard', w: 200, h: 200, x: 95, y: 126, cornerRadius: 22,
      fills: solid('#28231E'), strokes: solid(COL.borderSubtle, 0.3), strokeWeight: 1
    });
    isoCard.appendChild(mkRect(164, 164, { fills: imgPaint('3d_prambanan', 'FIT'), x: 18, y: 18 }));
    s.appendChild(isoCard);

    // Info banner
    const infoBanner = mkFrame({
      name: 'DigitalizationBanner', dir: 'VERTICAL', w: 350, x: 20, y: 348, pad: 14, gap: 10, cornerRadius: 16,
      fills: solid(COL.pill), strokes: solid(COL.borderSubtle, 0.3), strokeWeight: 1,
      counterSizing: 'FIXED'
    });
    s.appendChild(infoBanner);
    const bannerHead = mkFrame({ dir: 'HORIZONTAL', gap: 8, counterAlign: 'CENTER' });
    addChild(infoBanner, bannerHead);
    addChild(bannerHead, mkIcon('info', 16, COL.textGoldBright));
    addChild(bannerHead, mkText('Digitalisasi Model 3D Sedang Berjalan', { font: 'inter', weight: 'bold', size: 13, color: COL.textGoldTitle }));
    addChild(infoBanner, mkText('File GLB resmi baru tersedia untuk Candi Borobudur. Untuk Candi Prambanan, kamu bisa mengamati pratinjau arsitektur isometrik di atas atau uji coba GLB Borobudur.', {
      font: 'inter', weight: 'regular', size: 11.5, lh: 17, color: COL.textMuted, w: 322
    }));
    const tryGlbBtn = mkFrame({
      dir: 'HORIZONTAL', px: 12, py: 7, cornerRadius: 10, fills: solid(COL.goldFab), counterAlign: 'CENTER'
    });
    addChild(infoBanner, tryGlbBtn);
    addChild(tryGlbBtn, mkText('Coba GLB', { font: 'inter', weight: 'bold', size: 12, color: COL.textOnGold }));

    // Bottom sheet panel
    const sheet = mkFrame({
      dir: 'VERTICAL', w: 390, h: 266, x: 0, y: 578,
      topLeftRadius: 24, topRightRadius: 24, px: 22, pt: 16, pb: 26, gap: 10,
      fills: solid(COL.iconWell), strokes: solid(COL.borderSubtle, 0.25), strokeWeight: 1,
      primarySizing: 'FIXED', counterSizing: 'FIXED'
    });
    s.appendChild(sheet);
    addChild(sheet, mkRect(40, 4, { color: COL.borderSubtle, opacity: 0.35, cornerRadius: 2 }));
    addChild(sheet, mkText('02 • SLEMAN / KLATEN', { font: 'inter', weight: 'bold', size: 11, ls: 1, color: COL.textEyebrow }));
    addChild(sheet, mkText('Candi Prambanan', { font: 'lora', weight: 'semibold', size: 22, color: COL.textPrimary }));
    addChild(sheet, mkText('Kompleks candi Hindu Trimurti termegah di Indonesia dengan menara utama Siwa Mahadewa setinggi 47 meter.', {
      font: 'inter', weight: 'regular', size: 12.5, lh: 18, color: COL.textMuted, w: 346
    }));
    const readBtn = mkFrame({
      dir: 'HORIZONTAL', h: 48, gap: 8, cornerRadius: 14, fills: solid(COL.goldFab),
      primarySizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
    });
    addChild(sheet, readBtn, { hSize: 'FILL' });
    addChild(readBtn, mkIcon('book', 17, COL.textOnGold));
    addChild(readBtn, mkText('Baca Sejarah Lengkap', { font: 'inter', weight: 'bold', size: 14, color: COL.textOnGold }));

    frames['09'] = s;
    reportProgress(9, '09 — Tampilan 3D Candi (Pratinjau Isometrik)');
  }

  // 10 — Puzzle: Pilih Candi
  {
    const s = mkScreen(page, '10 — Puzzle: Pilih Candi', X(9), y, COL.canvas, true);
    const body = mkFrame({
      name: 'PuzzleSelectBody', dir: 'VERTICAL', w: 390, x: 0, y: 44, px: 20, pt: 8, pb: 90, gap: 12,
      counterSizing: 'FIXED'
    });
    s.appendChild(body);

    addSubHeaderBar(body, 'Pilih Candi Puzzle', '4×4');

    // 3-metric summary strip
    const strip = mkFrame({ dir: 'HORIZONTAL', gap: 8 });
    addChild(body, strip, { hSize: 'FILL' });
    const metrics = [
      { k: 'GRID', v: 'Grid 4×4' },
      { k: 'BATAS WAKTU', v: 'Timer 01:30' },
      { k: 'REWARD', v: '+50 Poin' }
    ];
    for (let i = 0; i < metrics.length; i++) {
      const m = metrics[i];
      const box = mkFrame({
        dir: 'VERTICAL', pad: 10, gap: 3, cornerRadius: 12,
        fills: solid(COL.surface), strokes: solid(COL.borderSubtle, 0.2), strokeWeight: 1
      });
      addChild(strip, box, { hSize: 'FILL' });
      addChild(box, mkText(m.k, { font: 'inter', weight: 'bold', size: 9.5, ls: 0.7, color: COL.textEyebrow }));
      addChild(box, mkText(m.v, { font: 'inter', weight: 'bold', size: 12.5, color: COL.textGoldTitle }));
    }

    addChild(body, mkText('Pilih Candi Sebelum Memulai', { font: 'lora', weight: 'semibold', size: 17, color: COL.textPrimary }));

    const temples = [
      { key: 'borobudurbg', name: 'Candi Borobudur', loc: 'Magelang, Jawa Tengah', selected: true },
      { key: 'prambananbg', name: 'Candi Prambanan', loc: 'Sleman / Klaten, Jawa Tengah', selected: false },
      { key: 'mendutbg', name: 'Candi Mendut', loc: 'Magelang, Jawa Tengah', selected: false },
      { key: 'pawonbg', name: 'Candi Pawon', loc: 'Magelang, Jawa Tengah', selected: false },
      { key: 'gedongbg', name: 'Candi Gedong Songo', loc: 'Kab. Semarang, Jawa Tengah', selected: false }
    ];
    for (let i = 0; i < temples.length; i++) {
      const tp = temples[i];
      const card = mkFrame({
        dir: 'HORIZONTAL', pad: 10, gap: 12, cornerRadius: 14,
        fills: solid(tp.selected ? COL.surfaceElevated : COL.surface),
        strokes: solid(tp.selected ? COL.goldFab : COL.borderSubtle, tp.selected ? 0.85 : 0.2),
        strokeWeight: tp.selected ? 1.5 : 1,
        counterAlign: 'CENTER'
      });
      addChild(body, card, { hSize: 'FILL' });
      addChild(card, mkFrame({
        w: 58, h: 58, cornerRadius: 10, fills: imgPaint(tp.key, 'FILL'),
        strokes: solid(COL.borderMedia, 0.3), strokeWeight: 1
      }));
      const tCol = mkFrame({ dir: 'VERTICAL', gap: 3 });
      addChild(card, tCol, { hSize: 'FILL' });
      addChild(tCol, mkText(tp.name, { font: 'lora', weight: 'semibold', size: 15, color: COL.textPrimary }));
      addChild(tCol, mkText(tp.loc, { font: 'inter', weight: 'regular', size: 11.5, color: COL.textMuted }));
      if (tp.selected) {
        const ck = mkFrame({
          dir: 'HORIZONTAL', w: 24, h: 24, cornerRadius: 12, fills: solid(COL.goldFab),
          primarySizing: 'FIXED', counterSizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
        });
        addChild(card, ck);
        addChild(ck, mkIcon('check', 14, COL.textOnGold));
      }
    }

    // Sticky bottom gold CTA
    const stickyBar = mkFrame({
      name: 'StickyCTA', w: 390, h: 80, x: 0, y: 764, px: 20, py: 14,
      fills: solid(COL.darkWell, 0.96), strokes: solid(COL.borderSubtle, 0.2), strokeWeight: 1
    });
    const startBtn = mkFrame({
      dir: 'HORIZONTAL', w: 350, h: 48, cornerRadius: 14, fills: solid(COL.goldFab),
      primarySizing: 'FIXED', counterSizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
    });
    addChild(startBtn, mkText('Mulai Puzzle Candi Borobudur (01:30)', { font: 'inter', weight: 'bold', size: 13.5, color: COL.textOnGold }));
    stickyBar.appendChild(startBtn);
    s.appendChild(stickyBar);

    frames['10'] = s;
    reportProgress(10, '10 — Puzzle: Pilih Candi');
  }

  return frames;
}
