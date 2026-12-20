// row4_states.js — Frames 32..42 (Row 4 Toasts, SnackBars, Loading, Empty, Error & Unlocked States at y = 3260)

function addFloatingSnackBar(screen, opts) {
  const bar = mkFrame({
    name: 'FloatingSnackBar',
    dir: 'HORIZONTAL',
    w: 354,
    x: 18,
    y: opts.y || 670,
    px: 14,
    py: 12,
    gap: 10,
    cornerRadius: 14,
    fills: solid(opts.bg || COL.snackBg),
    strokes: opts.border ? solid(opts.border, opts.borderOp === undefined ? 1 : opts.borderOp) : [],
    strokeWeight: opts.border ? 1.1 : 0,
    counterSizing: 'FIXED',
    counterAlign: 'CENTER',
    effects: [{
      type: 'DROP_SHADOW',
      color: { r: 0, g: 0, b: 0, a: 0.35 },
      offset: { x: 0, y: 6 },
      radius: 16,
      visible: true,
      blendMode: 'NORMAL'
    }]
  });
  screen.appendChild(bar);
  if (opts.icon) {
    addChild(bar, mkIcon(opts.icon, 18, opts.iconColor || COL.textGoldBright));
  }
  addChild(bar, mkText(opts.text, {
    font: 'inter', weight: 'medium', size: 12, lh: 16.5, color: opts.textColor || COL.creamText, w: 292
  }));
  return bar;
}

function buildRow4States(page, y, baseFrames, reportProgress) {
  const frames = {};
  const X = (i) => 100 + i * 450;

  // 32 — Toast: Asisten AI Diblokir saat Kuis
  {
    const s = cloneScreenBase(baseFrames['14'], '32 — Toast: Asisten AI Diblokir saat Kuis', X(0), y, page);
    addFloatingSnackBar(s, {
      bg: COL.snackAiBg,
      border: COL.borderSubtle,
      borderOp: 0.35,
      icon: 'lock',
      iconColor: COL.textGoldBright,
      text: 'Asisten AI diblokir saat sedang mengerjakan soal kuis.',
      y: 672
    });
    frames['32'] = s;
    reportProgress(32, '32 — Toast: Asisten AI Diblokir saat Kuis');
  }

  // 33 — Toast: Monograf Sejarah Tuntas (50%)
  {
    const s = cloneScreenBase(baseFrames['06'], '33 — Toast: Monograf Sejarah Tuntas (50%)', X(1), y, page);
    addFloatingSnackBar(s, {
      bg: COL.snackBg,
      border: COL.readingGold,
      borderOp: 1,
      icon: 'checkCircle',
      iconColor: COL.kuisGold,
      text: 'Sejarah Candi Borobudur tuntas (50%) · +50 poin! Baca Budaya untuk 100%.',
      y: 748
    });
    frames['33'] = s;
    reportProgress(33, '33 — Toast: Monograf Sejarah Tuntas (50%)');
  }

  // 34 — Toast: Ringkasan Paspor Disalin
  {
    const s = cloneScreenBase(baseFrames['22'], '34 — Toast: Ringkasan Paspor Disalin', X(2), y, page);
    addFloatingSnackBar(s, {
      bg: COL.snackBg,
      border: COL.borderSubtle,
      borderOp: 0.3,
      icon: 'copy',
      iconColor: COL.textGoldSoft,
      text: 'Ringkasan Paspor Candi disalin ke clipboard.',
      y: 672
    });
    frames['34'] = s;
    reportProgress(34, '34 — Toast: Ringkasan Paspor Disalin');
  }

  // 35 — Toast: Progres Baca Diatur Ulang
  {
    const s = cloneScreenBase(baseFrames['21'], '35 — Toast: Progres Baca Diatur Ulang', X(3), y, page);
    addFloatingSnackBar(s, {
      bg: COL.snackBg,
      border: COL.borderSubtle,
      borderOp: 0.3,
      icon: 'refresh',
      iconColor: COL.textGoldSoft,
      text: 'Progres baca lokal diatur ulang ke 0/9.',
      y: 672
    });
    frames['35'] = s;
    reportProgress(35, '35 — Toast: Progres Baca Diatur Ulang');
  }

  // 36 — Toast: Bantuan Kuis & Salin Peringkat
  {
    const s = cloneScreenBase(baseFrames['14'], '36 — Toast: Bantuan Kuis & Salin Peringkat', X(4), y, page);
    addFloatingSnackBar(s, {
      bg: '#433B31',
      border: COL.borderHelp,
      borderOp: 0.4,
      icon: 'info',
      iconColor: COL.textGoldBright,
      text: 'Pilih salah satu jawaban A/B/C/D lalu ketuk Periksa jawaban.',
      y: 616
    });
    addFloatingSnackBar(s, {
      bg: '#433B31',
      border: COL.borderHelp,
      borderOp: 0.4,
      icon: 'share',
      iconColor: COL.textGoldSoft,
      text: 'Tautan papan peringkat disalin!',
      y: 678
    });
    frames['36'] = s;
    reportProgress(36, '36 — Toast: Bantuan Kuis & Salin Peringkat');
  }

  // 37 — State Loading: Login Google
  {
    const s = cloneScreenBase(baseFrames['02'], '37 — State Loading: Login Google', X(5), y, page);
    const btn = findByName(s, 'BtnGoogleLogin');
    if (btn) {
      btn.name = 'BtnGoogleLoading';
      btn.fills = solid('#2F5FAA');
      btn.strokes = solid(COL.googleBlue, 0.9);
      btn.strokeWeight = 1.5;
      const oldKids = btn.children.slice();
      for (let i = 0; i < oldKids.length; i++) oldKids[i].remove();
      const spinnerSvg = `<svg width="18" height="18" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg"><circle cx="12" cy="12" r="8.5" stroke="#93C5FD" stroke-width="2.4" stroke-opacity="0.35"/><path d="M12 3.5A8.5 8.5 0 0 1 20.5 12" stroke="#FFFFFF" stroke-width="2.4" stroke-linecap="round"/></svg>`;
      addChild(btn, figma.createNodeFromSvg(spinnerSvg));
      addChild(btn, mkText('Membuka pilihan akun...', { font: 'inter', weight: 'semibold', size: 14, color: '#FFFFFF' }));
    }

    frames['37'] = s;
    reportProgress(37, '37 — State Loading: Login Google');
  }

  // 38 — State Error: Gagal Login Google
  {
    const s = cloneScreenBase(baseFrames['02'], '38 — State Error: Gagal Login Google', X(6), y, page);
    addFloatingSnackBar(s, {
      bg: COL.snackErrBg,
      border: COL.dialogBorderRed,
      borderOp: 0.45,
      icon: 'warning',
      iconColor: '#F5B8B0',
      text: 'Gagal login Google: Koneksi terputus atau autentikasi dibatalkan.',
      y: 752
    });
    frames['38'] = s;
    reportProgress(38, '38 — State Error: Gagal Login Google');
  }

  // 39 — State Empty: Pencarian Jelajah Kosong
  {
    const s = mkScreen(page, '39 — State Empty: Pencarian Jelajah Kosong', X(7), y, COL.jelajahBg, true);
    const body = mkFrame({
      name: 'JelajahEmptyBody', dir: 'VERTICAL', w: 390, x: 0, y: 44, px: 20, pt: 10, pb: 96, gap: 14,
      counterSizing: 'FIXED'
    });
    s.appendChild(body);

    addChild(body, mkText('Sembilan candi.\nBanyak cerita.', {
      font: 'lora', weight: 'semibold', size: 25, lh: 31, color: COL.textPrimary, w: 350
    }));
    addChild(body, mkText('Pilih candi untuk melihat pratinjau 3D dan membaca sejarahnya.', {
      font: 'inter', weight: 'regular', size: 12.5, lh: 18, color: COL.textMuted, w: 350
    }));

    const searchBar = mkFrame({
      dir: 'HORIZONTAL', h: 44, px: 14, cornerRadius: 14,
      fills: solid(COL.surface), strokes: solid(COL.goldFab, 0.55), strokeWeight: 1.2,
      primarySizing: 'FIXED', primaryAlign: 'SPACE_BETWEEN', counterAlign: 'CENTER'
    });
    addChild(body, searchBar, { hSize: 'FILL' });
    const leftSearch = mkFrame({ dir: 'HORIZONTAL', gap: 10, counterAlign: 'CENTER' });
    addChild(searchBar, leftSearch);
    addChild(leftSearch, mkIcon('search', 17, COL.textGoldBright));
    addChild(leftSearch, mkText('Candi Majapahit', { font: 'inter', weight: 'medium', size: 13, color: COL.textPrimary }));
    addChild(searchBar, mkIcon('close', 16, COL.textMuted));

    const emptyCard = mkFrame({
      dir: 'VERTICAL', h: 320, pad: 24, gap: 12, cornerRadius: 18,
      fills: solid(COL.jelajahCard), strokes: solid(COL.borderSubtle, 0.25), strokeWeight: 1,
      primarySizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
    });
    addChild(body, emptyCard, { hSize: 'FILL' });
    const ic = mkFrame({
      dir: 'HORIZONTAL', w: 54, h: 54, cornerRadius: 27, fills: solid(COL.surface),
      primarySizing: 'FIXED', counterSizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
    });
    addChild(emptyCard, ic);
    addChild(ic, mkIcon('search', 24, COL.textMuted));
    addChild(emptyCard, mkText('Tidak ada candi yang sesuai pencarian.', {
      font: 'lora', weight: 'semibold', size: 16, color: COL.textPrimary, align: 'CENTER', w: 260
    }));
    addChild(emptyCard, mkText('Coba kata kunci seperti Borobudur, Prambanan, Mendut, atau Sukuh.', {
      font: 'inter', weight: 'regular', size: 12, lh: 17, color: COL.textMuted, align: 'CENTER', w: 260
    }));

    addBottomNav(s, 'jelajah', false);
    frames['39'] = s;
    reportProgress(39, '39 — State Empty: Pencarian Jelajah Kosong');
  }

  // 40 — State Empty: Papan Peringkat (0 Penjelajah)
  {
    const s = mkScreen(page, '40 — State Empty: Papan Peringkat (0 Penjelajah)', X(8), y, COL.jelajahBg, true);
    const body = mkFrame({
      name: 'LeaderboardEmptyBody', dir: 'VERTICAL', w: 390, x: 0, y: 44, px: 20, pt: 8, pb: 96, gap: 14,
      counterSizing: 'FIXED'
    });
    s.appendChild(body);

    addTopHeader(body, 'Kuis', null, 'share');

    const switcher = mkFrame({ dir: 'HORIZONTAL', pad: 4, gap: 4, cornerRadius: 14, fills: solid(COL.surface) });
    addChild(body, switcher, { hSize: 'FILL' });
    const tK = mkFrame({ dir: 'HORIZONTAL', h: 36, cornerRadius: 11, fills: [], primarySizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER' });
    addChild(switcher, tK, { hSize: 'FILL' });
    addChild(tK, mkText('Kuis', { font: 'inter', weight: 'semibold', size: 13, color: COL.textMuted }));
    const tL = mkFrame({ dir: 'HORIZONTAL', h: 36, cornerRadius: 11, fills: solid(COL.kuisTab), primarySizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER' });
    addChild(switcher, tL, { hSize: 'FILL' });
    addChild(tL, mkText('Papan peringkat', { font: 'inter', weight: 'bold', size: 13, color: COL.textOnGold }));

    const emptyCard = mkFrame({
      dir: 'VERTICAL', pad: 24, gap: 12, cornerRadius: 18,
      fills: solid(COL.surface), strokes: solid(COL.borderSubtle, 0.25), strokeWeight: 1,
      counterAlign: 'CENTER'
    });
    addChild(body, emptyCard, { hSize: 'FILL' });
    const tc = mkFrame({
      dir: 'HORIZONTAL', w: 58, h: 58, cornerRadius: 29, fills: solid(COL.darkWell),
      strokes: solid(COL.borderSubtle, 0.35), strokeWeight: 1,
      primarySizing: 'FIXED', counterSizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
    });
    addChild(emptyCard, tc);
    addChild(tc, mkIcon('trophy', 26, COL.textGoldBright));
    addChild(emptyCard, mkText('0 Penjelajah di Papan Peringkat', {
      font: 'lora', weight: 'bold', size: 18, color: COL.textPrimary, align: 'CENTER', w: 290
    }));
    addChild(emptyCard, mkText('Belum ada skor tercatat saat ini. Selesaikan kuis atau baca monograf untuk mencatat skor pertama.', {
      font: 'inter', weight: 'regular', size: 12.5, lh: 18, color: COL.textMuted, align: 'CENTER', w: 290
    }));

    addBottomNav(s, 'kuis', false);
    frames['40'] = s;
    reportProgress(40, '40 — State Empty: Papan Peringkat (0 Penjelajah)');
  }

  // 41 — State Error: Kendala Koneksi AI (Laras)
  {
    const s = cloneScreenBase(baseFrames['20'], '41 — State Error: Kendala Koneksi AI (Laras)', X(9), y, page);
    const loadSlot = findByName(s, 'AiLoadingBubble');
    if (loadSlot) {
      loadSlot.name = 'AiErrorBubble';
      loadSlot.layoutMode = 'VERTICAL';
      loadSlot.counterAxisSizingMode = 'FIXED';
      loadSlot.primaryAxisSizingMode = 'AUTO';
      loadSlot.resize(350, 82);
      loadSlot.paddingTop = 14;
      loadSlot.paddingBottom = 14;
      loadSlot.paddingLeft = 14;
      loadSlot.paddingRight = 14;
      loadSlot.itemSpacing = 6;
      loadSlot.fills = solid(COL.snackErrBg);
      loadSlot.strokes = solid(COL.dialogBorderRed, 0.45);
      loadSlot.strokeWeight = 1.1;
      const oldKids = loadSlot.children.slice();
      for (let i = 0; i < oldKids.length; i++) oldKids[i].remove();

      const head = mkFrame({ dir: 'HORIZONTAL', gap: 6, counterAlign: 'CENTER' });
      addChild(loadSlot, head);
      addChild(head, mkIcon('warning', 15, '#F5B8B0'));
      addChild(head, mkText('Laras · Kendala Koneksi', { font: 'inter', weight: 'bold', size: 11.5, color: '#F5B8B0' }));
      addChild(loadSlot, mkText('Maaf, Laras sedang mengalami kendala koneksi. Silakan coba beberapa saat lagi.', {
        font: 'inter', weight: 'regular', size: 12.5, lh: 18, color: COL.creamText, w: 322
      }));
    }

    frames['41'] = s;
    reportProgress(41, '41 — State Error: Kendala Koneksi AI (Laras)');
  }

  // 42 — State Unlocked: Pencapaian 9/9 Penjaga Warisan
  {
    const s = mkScreen(page, '42 — State Unlocked: Pencapaian 9/9 Penjaga Warisan', X(10), y, COL.pasporBg, true);
    const body = mkFrame({
      name: 'AchievementUnlockedBody', dir: 'VERTICAL', w: 390, x: 0, y: 44, px: 20, pt: 8, pb: 26, gap: 14,
      counterSizing: 'FIXED'
    });
    s.appendChild(body);

    addChild(body, mkText('PENCAPAIAN · PROGRES BELAJAR', { font: 'inter', weight: 'bold', size: 10.5, ls: 0.9, color: COL.textEyebrow }));
    addSubHeaderBar(body, 'Pencapaian');

    // Unlocked gold medallion card
    const medCard = mkFrame({
      dir: 'VERTICAL', pad: 18, gap: 12, cornerRadius: 18,
      fills: solid(COL.surfaceElevated), strokes: solid(COL.goldFab, 0.85), strokeWeight: 1.4, counterAlign: 'CENTER'
    });
    addChild(body, medCard, { hSize: 'FILL' });
    const medIcon = mkFrame({
      dir: 'HORIZONTAL', w: 72, h: 72, cornerRadius: 36,
      fills: solid(COL.goldFab), strokes: solid(COL.borderFab, 0.9), strokeWeight: 2,
      primarySizing: 'FIXED', counterSizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
    });
    addChild(medCard, medIcon);
    addChild(medIcon, mkIcon('award', 34, COL.textOnGold));
    addChild(medCard, mkText('Penjaga Warisan', { font: 'lora', weight: 'bold', size: 22, color: COL.textGoldTitle }));

    const stPill = mkFrame({ dir: 'HORIZONTAL', gap: 6, px: 12, py: 5, cornerRadius: 12, fills: solid(COL.greenOk), counterAlign: 'CENTER' });
    addChild(medCard, stPill);
    addChild(stPill, mkIcon('checkCircle', 13, COL.creamText));
    addChild(stPill, mkText('Telah diraih · 9/9 Tuntas', { font: 'inter', weight: 'bold', size: 11.5, color: COL.creamText }));

    const pTrack = mkFrame({ h: 8, cornerRadius: 4, fills: solid(COL.goldFab) });
    addChild(medCard, pTrack, { hSize: 'FILL' });
    addChild(medCard, mkText('Semua 9 materi candi sudah kamu tuntaskan. Kamu dapat meninjau ulang kapan saja di Riwayat belajar.', {
      font: 'inter', weight: 'regular', size: 12, lh: 17.5, color: COL.creamText, align: 'CENTER', w: 310
    }));

    const milestones = [
      { n: '✓', t: 'Jelajahi 3 Candi Pertama', d: '3 / 3 tuntas' },
      { n: '✓', t: 'Jelajahi 6 Candi Nusantara', d: '6 / 6 tuntas' },
      { n: '✓', t: 'Penjaga Warisan Penuh', d: '9 / 9 tuntas' }
    ];
    for (let i = 0; i < milestones.length; i++) {
      const m = milestones[i];
      const row = mkFrame({
        dir: 'HORIZONTAL', pad: 12, gap: 12, cornerRadius: 14,
        fills: solid(COL.surface), strokes: solid(COL.goldFab, 0.4), strokeWeight: 1, counterAlign: 'CENTER'
      });
      addChild(body, row, { hSize: 'FILL' });
      const nc = mkFrame({
        dir: 'HORIZONTAL', w: 32, h: 32, cornerRadius: 16, fills: solid(COL.goldFab),
        primarySizing: 'FIXED', counterSizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
      });
      addChild(row, nc);
      addChild(nc, mkText(m.n, { font: 'inter', weight: 'bold', size: 13, color: COL.textOnGold }));
      const mc = mkFrame({ dir: 'VERTICAL', gap: 2 });
      addChild(row, mc, { hSize: 'FILL' });
      addChild(mc, mkText(m.t, { font: 'inter', weight: 'semibold', size: 13, color: COL.textPrimary }));
      addChild(mc, mkText(m.d, { font: 'inter', weight: 'medium', size: 11.5, color: COL.textGoldBright }));
    }

    const link = mkFrame({
      dir: 'HORIZONTAL', h: 44, cornerRadius: 14, fills: solid(COL.goldFab),
      primarySizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
    });
    addChild(body, link, { hSize: 'FILL' });
    addChild(link, mkText('Lihat riwayat belajar', { font: 'inter', weight: 'bold', size: 13.5, color: COL.textOnGold }));

    frames['42'] = s;
    reportProgress(42, '42 — State Unlocked: Pencapaian 9/9 Penjaga Warisan');
  }

  return frames;
}
