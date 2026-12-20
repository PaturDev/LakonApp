// row3_overlays.js — Frames 25..31 (Row 3 Pop-ups, Exit Dialogs, Fullscreen Modal & Bottom Sheets at y = 2220)

function buildConfirmationDialog(screen, title, bodyText, primaryLabel, dangerLabel) {
  screen.appendChild(mkRect(390, 844, { name: 'ModalScrim', color: '#000000', opacity: 0.68, x: 0, y: 0 }));

  const dialog = mkFrame({
    name: 'ConfirmDialog',
    dir: 'VERTICAL',
    w: 326,
    x: 32,
    y: 236,
    pad: 22,
    gap: 12,
    cornerRadius: 22,
    fills: solid(COL.surface),
    strokes: solid(COL.borderSubtle, 0.35),
    strokeWeight: 1.1,
    counterSizing: 'FIXED',
    counterAlign: 'CENTER',
    effects: [{
      type: 'DROP_SHADOW',
      color: { r: 0, g: 0, b: 0, a: 0.45 },
      offset: { x: 0, y: 12 },
      radius: 28,
      visible: true,
      blendMode: 'NORMAL'
    }]
  });
  screen.appendChild(dialog);

  const iconCircle = mkFrame({
    dir: 'HORIZONTAL', w: 52, h: 52, cornerRadius: 26,
    fills: solid(COL.dialogIconBg), strokes: solid(COL.dialogBorderRed, 0.45), strokeWeight: 1.2,
    primarySizing: 'FIXED', counterSizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
  });
  addChild(dialog, iconCircle);
  addChild(iconCircle, mkIcon('warning', 24, COL.dialogWarn));

  addChild(dialog, mkText(title, {
    font: 'lora', weight: 'bold', size: 19, color: COL.textPrimary, align: 'CENTER', w: 280
  }));
  addChild(dialog, mkText(bodyText, {
    font: 'inter', weight: 'regular', size: 12.5, lh: 18.5, color: COL.textMuted, align: 'CENTER', w: 280
  }));

  addChild(dialog, mkFrame({ h: 4 }));

  const primaryBtn = mkFrame({
    dir: 'HORIZONTAL', h: 46, cornerRadius: 13, fills: solid(COL.goldFab),
    primarySizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
  });
  addChild(dialog, primaryBtn, { hSize: 'FILL' });
  addChild(primaryBtn, mkText(primaryLabel, { font: 'inter', weight: 'bold', size: 13.5, color: COL.dialogBtnText }));

  const dangerBtn = mkFrame({
    dir: 'HORIZONTAL', h: 46, cornerRadius: 13,
    fills: solid('#2B241E'), strokes: solid(COL.dialogBorderRed, 0.55), strokeWeight: 1.1,
    primarySizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
  });
  addChild(dialog, dangerBtn, { hSize: 'FILL' });
  addChild(dangerBtn, mkText(dangerLabel, { font: 'inter', weight: 'semibold', size: 13.5, color: COL.dialogDangerText }));
}

function buildRow3Overlays(page, y, baseFrames, reportProgress) {
  const frames = {};
  const X = (i) => 100 + i * 450;

  // 25 — Dialog Konfirmasi: Keluar dari Kuis?
  {
    const s = cloneScreenBase(baseFrames['14'], '25 — Dialog Konfirmasi: Keluar dari Kuis?', X(0), y, page);
    buildConfirmationDialog(
      s,
      'Keluar dari Kuis?',
      'Kamu sedang mengerjakan soal kuis. Jika berpindah ke Beranda sekarang, progres jawaban saat ini akan hilang dan kuis harus diulang dari awal.',
      'Lanjutkan Kuis',
      'Keluar ke Beranda'
    );
    frames['25'] = s;
    reportProgress(25, '25 — Dialog Konfirmasi: Keluar dari Kuis?');
  }

  // 26 — Dialog Konfirmasi: Keluar dari Puzzle?
  {
    const s = cloneScreenBase(baseFrames['11'], '26 — Dialog Konfirmasi: Keluar dari Puzzle?', X(1), y, page);
    buildConfirmationDialog(
      s,
      'Keluar dari Puzzle?',
      'Kamu sedang menyusun puzzle 4×4. Jika keluar sekarang, susunan keping dan timer 01:30 akan diulang dari awal.',
      'Lanjutkan Puzzle',
      'Keluar ke Pilih Candi'
    );
    frames['26'] = s;
    reportProgress(26, '26 — Dialog Konfirmasi: Keluar dari Puzzle?');
  }

  // 27 — Fullscreen Modal: Peta Candi Interaktif
  {
    const s = mkScreen(page, '27 — Fullscreen Modal: Peta Candi Interaktif', X(2), y, '#181410', true);

    const hdr = mkFrame({
      name: 'ModalTopBar', dir: 'HORIZONTAL', w: 390, h: 52, x: 0, y: 44, px: 20,
      primarySizing: 'FIXED', counterSizing: 'FIXED', primaryAlign: 'SPACE_BETWEEN', counterAlign: 'CENTER'
    });
    s.appendChild(hdr);
    addChild(hdr, mkText('Peta Candi', { font: 'lora', weight: 'semibold', size: 20, color: COL.textPrimary }));
    const closeCircle = mkFrame({
      dir: 'HORIZONTAL', w: 36, h: 36, cornerRadius: 18,
      fills: solid(COL.surface), strokes: solid(COL.borderSubtle, 0.3), strokeWeight: 1,
      primarySizing: 'FIXED', counterSizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
    });
    addChild(hdr, closeCircle);
    addChild(closeCircle, mkIcon('close', 17, COL.textPrimary));

    // Zoomable full map canvas
    s.appendChild(mkRect(390, 620, {
      name: 'ZoomedMapView',
      fills: imgPaint('peta', 'FIT'),
      x: 0,
      y: 108
    }));

    // Zoom controls (+/-)
    const zoomPanel = mkFrame({
      name: 'ZoomControls', dir: 'VERTICAL', w: 40, x: 332, y: 654, pad: 4, gap: 4, cornerRadius: 12,
      fills: solid(COL.surface, 0.92), strokes: solid(COL.borderSubtle, 0.35), strokeWeight: 1,
      counterSizing: 'FIXED', counterAlign: 'CENTER'
    });
    addChild(zoomPanel, mkText('+', { font: 'inter', weight: 'bold', size: 18, color: COL.textPrimary, align: 'CENTER' }));
    addChild(zoomPanel, mkRect(24, 1, { color: COL.borderSubtle, opacity: 0.3 }));
    addChild(zoomPanel, mkText('−', { font: 'inter', weight: 'bold', size: 18, color: COL.textPrimary, align: 'CENTER' }));
    s.appendChild(zoomPanel);

    // Bottom hint pill
    const hintPill = mkFrame({
      name: 'ZoomHintPill', dir: 'HORIZONTAL', x: 38, y: 766, px: 16, py: 10, cornerRadius: 20,
      fills: solid(COL.surface, 0.94), strokes: solid(COL.borderSubtle, 0.35), strokeWeight: 1
    });
    addChild(hintPill, mkText('Cubit layar untuk memperbesar lokasi candi', {
      font: 'inter', weight: 'medium', size: 12.5, color: COL.textGoldSoft
    }));
    s.appendChild(hintPill);

    frames['27'] = s;
    reportProgress(27, '27 — Fullscreen Modal: Peta Candi Interaktif');
  }

  // 28 — Bottom Sheet: Ketentuan Layanan
  {
    const s = cloneScreenBase(baseFrames['02'], '28 — Bottom Sheet: Ketentuan Layanan', X(3), y, page);
    s.appendChild(mkRect(390, 844, { name: 'ModalScrim', color: '#000000', opacity: 0.62, x: 0, y: 0 }));

    const sheet = mkFrame({
      name: 'LegalBottomSheet', dir: 'VERTICAL', w: 390, h: 376, x: 0, y: 468,
      topLeftRadius: 22, topRightRadius: 22, px: 24, pt: 14, pb: 28, gap: 12,
      fills: solid(COL.pasporCream),
      primarySizing: 'FIXED', counterSizing: 'FIXED'
    });
    s.appendChild(sheet);

    const handleWrap = mkFrame({ dir: 'HORIZONTAL', primaryAlign: 'CENTER' });
    addChild(sheet, handleWrap, { hSize: 'FILL' });
    addChild(handleWrap, mkRect(42, 4, { color: COL.inkSoft, opacity: 0.35, cornerRadius: 2 }));

    addChild(sheet, mkText('Ketentuan Layanan LAKON', { font: 'lora', weight: 'bold', size: 19, color: COL.inkDark }));
    addChild(sheet, mkText('LakonApp menyediakan materi edukasi sejarah, budaya, dan visualisasi 3D candi Jawa Tengah untuk pembelajaran publik. Poin jelajah dan peringkat tersimpan pada akun yang ditautkan.', {
      font: 'inter', weight: 'regular', size: 12.5, lh: 18.5, color: COL.inkMuted, w: 342
    }));

    addChild(sheet, mkRect(342, 1, { color: COL.inkSoft, opacity: 0.2 }));
    addChild(sheet, mkText('Kebijakan Privasi CANDI', { font: 'lora', weight: 'semibold', size: 15.5, color: COL.inkDark }));
    addChild(sheet, mkText('Data profil dasar hanya dipakai untuk sinkronisasi progres paspor belajar dan leaderboard.', {
      font: 'inter', weight: 'regular', size: 12, lh: 17.5, color: COL.inkMuted, w: 342
    }));

    const okBtn = mkFrame({
      dir: 'HORIZONTAL', h: 46, cornerRadius: 13, fills: solid(COL.inkDark),
      primarySizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
    });
    addChild(sheet, okBtn, { hSize: 'FILL' });
    addChild(okBtn, mkText('Mengerti', { font: 'inter', weight: 'bold', size: 13.5, color: COL.pasporCream }));

    frames['28'] = s;
    reportProgress(28, '28 — Bottom Sheet: Ketentuan Layanan');
  }

  // 29 — Bottom Sheet: Ubah Profil Paspor
  {
    const s = cloneScreenBase(baseFrames['21'], '29 — Bottom Sheet: Ubah Profil Paspor', X(4), y, page);
    s.appendChild(mkRect(390, 844, { name: 'ModalScrim', color: '#000000', opacity: 0.62, x: 0, y: 0 }));

    const sheet = mkFrame({
      name: 'EditProfileSheet', dir: 'VERTICAL', w: 390, h: 382, x: 0, y: 462,
      topLeftRadius: 22, topRightRadius: 22, px: 22, pt: 14, pb: 28, gap: 12,
      fills: solid(COL.surface), strokes: solid(COL.borderSubtle, 0.3), strokeWeight: 1,
      primarySizing: 'FIXED', counterSizing: 'FIXED'
    });
    s.appendChild(sheet);

    const handleWrap = mkFrame({ dir: 'HORIZONTAL', primaryAlign: 'CENTER' });
    addChild(sheet, handleWrap, { hSize: 'FILL' });
    addChild(handleWrap, mkRect(42, 4, { color: COL.borderSubtle, opacity: 0.35, cornerRadius: 2 }));

    addChild(sheet, mkText('Ubah profil Paspor Candi', { font: 'lora', weight: 'bold', size: 18.5, color: COL.textPrimary }));

    const fields = [
      { label: 'Nama penjelajah', val: 'Penjelajah Tamu' },
      { label: 'Gelar tampilan', val: 'Penjelajah Nusantara' }
    ];
    for (let i = 0; i < fields.length; i++) {
      const f = fields[i];
      const wrap = mkFrame({ dir: 'VERTICAL', gap: 5 });
      addChild(sheet, wrap, { hSize: 'FILL' });
      addChild(wrap, mkText(f.label, { font: 'inter', weight: 'semibold', size: 11.5, color: COL.textEyebrow }));
      const box = mkFrame({
        dir: 'HORIZONTAL', h: 44, px: 14, cornerRadius: 12,
        fills: solid(COL.darkWell), strokes: solid(COL.borderSubtle, 0.35), strokeWeight: 1,
        primarySizing: 'FIXED', counterAlign: 'CENTER'
      });
      addChild(wrap, box, { hSize: 'FILL' });
      addChild(box, mkText(f.val, { font: 'inter', weight: 'medium', size: 13.5, color: COL.textPrimary }));
    }

    addChild(sheet, mkFrame({ h: 4 }));
    const saveBtn = mkFrame({
      dir: 'HORIZONTAL', h: 48, cornerRadius: 14, fills: solid(COL.goldFab),
      primarySizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
    });
    addChild(sheet, saveBtn, { hSize: 'FILL' });
    addChild(saveBtn, mkText('Simpan perubahan', { font: 'inter', weight: 'bold', size: 14, color: COL.textOnGold }));

    frames['29'] = s;
    reportProgress(29, '29 — Bottom Sheet: Ubah Profil Paspor');
  }

  // 30 — Bottom Sheet: Pengaturan Paspor (Tamu)
  {
    const s = cloneScreenBase(baseFrames['21'], '30 — Bottom Sheet: Pengaturan Paspor (Tamu)', X(5), y, page);
    s.appendChild(mkRect(390, 844, { name: 'ModalScrim', color: '#000000', opacity: 0.62, x: 0, y: 0 }));

    const sheet = mkFrame({
      name: 'PassportSettingsGuestSheet', dir: 'VERTICAL', w: 390, h: 318, x: 0, y: 526,
      topLeftRadius: 22, topRightRadius: 22, px: 22, pt: 14, pb: 28, gap: 12,
      fills: solid(COL.surface), strokes: solid(COL.borderSubtle, 0.3), strokeWeight: 1,
      primarySizing: 'FIXED', counterSizing: 'FIXED'
    });
    s.appendChild(sheet);

    const handleWrap = mkFrame({ dir: 'HORIZONTAL', primaryAlign: 'CENTER' });
    addChild(sheet, handleWrap, { hSize: 'FILL' });
    addChild(handleWrap, mkRect(42, 4, { color: COL.borderSubtle, opacity: 0.35, cornerRadius: 2 }));

    addChild(sheet, mkText('Pengaturan Paspor Candi', { font: 'lora', weight: 'bold', size: 18.5, color: COL.textPrimary }));

    // Google link option
    const linkTile = mkFrame({
      dir: 'HORIZONTAL', pad: 14, gap: 12, cornerRadius: 14,
      fills: solid(COL.googleBlue, 0.16), strokes: solid(COL.googleBlue, 0.55), strokeWeight: 1, counterAlign: 'CENTER'
    });
    addChild(sheet, linkTile, { hSize: 'FILL' });
    addChild(linkTile, mkIcon('link', 20, '#93C5FD'));
    const lCol = mkFrame({ dir: 'VERTICAL', gap: 2 });
    addChild(linkTile, lCol, { hSize: 'FILL' });
    addChild(lCol, mkText('Tautkan akun Google', { font: 'inter', weight: 'bold', size: 13.5, color: '#FFFFFF' }));
    addChild(lCol, mkText('Aktifkan Peringkat & simpan progres secara permanen', { font: 'inter', weight: 'regular', size: 11.5, color: '#DBEAFE', w: 264 }));

    // Reset option
    const resetTile = mkFrame({
      dir: 'HORIZONTAL', pad: 14, gap: 12, cornerRadius: 14,
      fills: solid(COL.darkWell), strokes: solid(COL.borderSubtle, 0.25), strokeWeight: 1, counterAlign: 'CENTER'
    });
    addChild(sheet, resetTile, { hSize: 'FILL' });
    addChild(resetTile, mkIcon('refresh', 18, COL.textGoldSoft));
    addChild(resetTile, mkText('Atur ulang progres baca', { font: 'inter', weight: 'semibold', size: 13.5, color: COL.textPrimary }));

    frames['30'] = s;
    reportProgress(30, '30 — Bottom Sheet: Pengaturan Paspor (Tamu)');
  }

  // 31 — Bottom Sheet: Pengaturan Paspor (Login / Keluar)
  {
    const s = cloneScreenBase(baseFrames['21'], '31 — Bottom Sheet: Pengaturan Paspor (Login / Keluar)', X(6), y, page);
    s.appendChild(mkRect(390, 844, { name: 'ModalScrim', color: '#000000', opacity: 0.62, x: 0, y: 0 }));

    const sheet = mkFrame({
      name: 'PassportSettingsAuthSheet', dir: 'VERTICAL', w: 390, h: 368, x: 0, y: 476,
      topLeftRadius: 22, topRightRadius: 22, px: 22, pt: 14, pb: 28, gap: 12,
      fills: solid(COL.surface), strokes: solid(COL.borderSubtle, 0.3), strokeWeight: 1,
      primarySizing: 'FIXED', counterSizing: 'FIXED'
    });
    s.appendChild(sheet);

    const handleWrap = mkFrame({ dir: 'HORIZONTAL', primaryAlign: 'CENTER' });
    addChild(sheet, handleWrap, { hSize: 'FILL' });
    addChild(handleWrap, mkRect(42, 4, { color: COL.borderSubtle, opacity: 0.35, cornerRadius: 2 }));

    addChild(sheet, mkText('Pengaturan Paspor Candi', { font: 'lora', weight: 'bold', size: 18.5, color: COL.textPrimary }));

    // Connected account badge
    const accStrip = mkFrame({
      dir: 'HORIZONTAL', px: 14, py: 10, gap: 10, cornerRadius: 12,
      fills: solid(COL.pill), strokes: solid(COL.borderSubtle, 0.25), strokeWeight: 1, counterAlign: 'CENTER'
    });
    addChild(sheet, accStrip, { hSize: 'FILL' });
    addChild(accStrip, mkIcon('checkCircle', 16, '#89B079'));
    addChild(accStrip, mkText('Terhubung · paturnmasi@gmail.com', { font: 'inter', weight: 'medium', size: 12.5, color: COL.textGoldSoft }));

    const resetTile = mkFrame({
      dir: 'HORIZONTAL', pad: 14, gap: 12, cornerRadius: 14,
      fills: solid(COL.darkWell), strokes: solid(COL.borderSubtle, 0.25), strokeWeight: 1, counterAlign: 'CENTER'
    });
    addChild(sheet, resetTile, { hSize: 'FILL' });
    addChild(resetTile, mkIcon('refresh', 18, COL.textGoldSoft));
    addChild(resetTile, mkText('Atur ulang progres baca', { font: 'inter', weight: 'semibold', size: 13.5, color: COL.textPrimary }));

    const logoutTile = mkFrame({
      dir: 'HORIZONTAL', pad: 14, gap: 12, cornerRadius: 14,
      fills: solid(COL.dialogIconBg), strokes: solid(COL.dialogBorderRed, 0.45), strokeWeight: 1, counterAlign: 'CENTER'
    });
    addChild(sheet, logoutTile, { hSize: 'FILL' });
    addChild(logoutTile, mkIcon('logout', 18, COL.dialogDangerText));
    addChild(logoutTile, mkText('Keluar dari akun Google', { font: 'inter', weight: 'bold', size: 13.5, color: COL.dialogDangerText }));

    frames['31'] = s;
    reportProgress(31, '31 — Bottom Sheet: Pengaturan Paspor (Login / Keluar)');
  }

  return frames;
}
