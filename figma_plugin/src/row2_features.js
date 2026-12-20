// row2_features.js — Frames 11..24 (Row 2 at y = 1180, x = 100 + i * 450)

function buildRow2Screens(page, y, reportProgress) {
  const frames = {};
  const X = (i) => 100 + i * 450;

  // 11 — Puzzle: Bermain 4x4
  {
    const s = mkScreen(page, '11 — Puzzle: Bermain 4×4', X(0), y, COL.canvas, true);
    const body = mkFrame({
      name: 'PuzzlePlayBody', dir: 'VERTICAL', w: 390, x: 0, y: 44, px: 20, pt: 8, pb: 20, gap: 12,
      counterSizing: 'FIXED'
    });
    s.appendChild(body);

    addSubHeaderBar(body, 'Candi Borobudur', '01:30');

    // Info banner
    const infoBanner = mkFrame({
      dir: 'VERTICAL', pad: 12, gap: 4, cornerRadius: 14,
      fills: solid(COL.surface), strokes: solid(COL.borderSubtle, 0.22), strokeWeight: 1
    });
    addChild(body, infoBanner, { hSize: 'FILL' });
    addChild(infoBanner, mkText('Magelang, Jawa Tengah · 0 salah', { font: 'inter', weight: 'semibold', size: 12, color: COL.textGoldSoft }));
    addChild(infoBanner, mkText('6 dari 16 keping foto terpasang', { font: 'inter', weight: 'regular', size: 11.5, color: COL.textMuted }));

    // Control row
    const ctrlRow = mkFrame({ dir: 'HORIZONTAL', primaryAlign: 'SPACE_BETWEEN', counterAlign: 'CENTER' });
    addChild(body, ctrlRow, { hSize: 'FILL' });
    addChild(ctrlRow, mkText('Grid 4×4 · 6/16', { font: 'inter', weight: 'bold', size: 13, color: COL.textPrimary }));
    const shuffleBtn = mkFrame({
      dir: 'HORIZONTAL', gap: 6, px: 12, py: 6, cornerRadius: 12,
      fills: solid(COL.pill), strokes: solid(COL.borderSubtle, 0.3), strokeWeight: 1, counterAlign: 'CENTER'
    });
    addChild(ctrlRow, shuffleBtn);
    addChild(shuffleBtn, mkIcon('refresh', 13, COL.textGoldSoft));
    addChild(shuffleBtn, mkText('Acak Ulang', { font: 'inter', weight: 'semibold', size: 12, color: COL.textGoldSoft }));

    // 4x4 Board (350 x 240)
    const board = mkFrame({
      name: 'PuzzleBoard4x4', w: 350, h: 244, cornerRadius: 14,
      fills: solid(COL.darkWell), strokes: solid(COL.borderMedia, 0.35), strokeWeight: 1.2
    });
    addChild(body, board);
    const tileW = 79;
    const tileH = 53;
    const gap = 6;
    const ox = 8;
    const oy = 8;
    const placedSet = { 0: true, 1: true, 2: true, 4: true, 5: true, 8: true };
    for (let r = 0; r < 4; r++) {
      for (let c = 0; c < 4; c++) {
        const idx = r * 4 + c;
        const tx = ox + c * (tileW + gap);
        const ty = oy + r * (tileH + gap);
        const isPlaced = !!placedSet[idx];
        const cell = mkFrame({
          dir: 'HORIZONTAL', w: tileW, h: tileH, x: tx, y: ty, cornerRadius: 7,
          fills: isPlaced ? imgPaint('borobudurbg', 'FILL') : solid(COL.surface, 0.65),
          strokes: solid(isPlaced ? COL.goldFab : COL.borderSubtle, isPlaced ? 0.75 : 0.25),
          strokeWeight: 1,
          dashPattern: isPlaced ? undefined : [4, 3],
          primarySizing: 'FIXED', counterSizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
        });
        if (!isPlaced) {
          addChild(cell, mkText(String(idx + 1), { font: 'inter', weight: 'bold', size: 11, color: COL.textCounter }));
        }
        board.appendChild(cell);
      }
    }

    // Bottom Tray
    addChild(body, mkText('Keping Foto Tersisa (10)', { font: 'inter', weight: 'semibold', size: 12, color: COL.textEyebrow }));
    const tray = mkFrame({
      name: 'PieceTray', dir: 'VERTICAL', pad: 12, gap: 8, cornerRadius: 16,
      fills: solid(COL.surface), strokes: solid(COL.borderSubtle, 0.22), strokeWeight: 1
    });
    addChild(body, tray, { hSize: 'FILL' });
    for (let rowIdx = 0; rowIdx < 2; rowIdx++) {
      const rFrame = mkFrame({ dir: 'HORIZONTAL', gap: 8 });
      addChild(tray, rFrame, { hSize: 'FILL' });
      for (let colIdx = 0; colIdx < 5; colIdx++) {
        const pNum = rowIdx * 5 + colIdx + 7;
        const pc = mkFrame({
          dir: 'HORIZONTAL', h: 56, cornerRadius: 8,
          fills: imgPaint('borobudurbg', 'FILL'),
          strokes: solid(COL.borderMedia, 0.4), strokeWeight: 1,
          primarySizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
        });
        addChild(rFrame, pc, { hSize: 'FILL' });
        const badge = mkFrame({
          dir: 'HORIZONTAL', w: 22, h: 22, cornerRadius: 11, fills: solid(COL.darkWell, 0.8),
          primarySizing: 'FIXED', counterSizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
        });
        addChild(pc, badge);
        addChild(badge, mkText(String(pNum), { font: 'inter', weight: 'bold', size: 10.5, color: COL.textPrimary }));
      }
    }

    frames['11'] = s;
    reportProgress(11, '11 — Puzzle: Bermain 4×4');
  }

  // 12 — Puzzle: Selesai (Menang)
  {
    const s = mkScreen(page, '12 — Puzzle: Selesai (Menang)', X(1), y, COL.canvas, true);
    const body = mkFrame({
      name: 'PuzzleWinBody', dir: 'VERTICAL', w: 390, x: 0, y: 44, px: 24, pt: 22, pb: 26, gap: 16,
      counterSizing: 'FIXED', counterAlign: 'CENTER'
    });
    s.appendChild(body);

    const starsRow = mkFrame({ dir: 'HORIZONTAL', gap: 10, counterAlign: 'CENTER' });
    addChild(body, starsRow);
    addChild(starsRow, mkIcon('star', 24, COL.goldFab));
    addChild(starsRow, mkIcon('star', 32, '#F6C136'));
    addChild(starsRow, mkIcon('star', 24, COL.goldFab));

    addChild(body, mkFrame({
      name: 'CompletedPhoto', w: 240, h: 170, cornerRadius: 18,
      fills: imgPaint('borobudurbg', 'FILL'), strokes: solid(COL.goldFab, 0.9), strokeWeight: 2
    }));

    addChild(body, mkText('Candi Borobudur Terpasang!', {
      font: 'lora', weight: 'bold', size: 22, color: COL.textPrimary, align: 'CENTER', w: 330
    }));

    const ptsPill = mkFrame({
      dir: 'HORIZONTAL', gap: 6, px: 16, py: 8, cornerRadius: 18, fills: solid(COL.goldFab), counterAlign: 'CENTER'
    });
    addChild(body, ptsPill);
    addChild(ptsPill, mkIcon('trophy', 15, COL.textOnGold));
    addChild(ptsPill, mkText('+50 Poin', { font: 'inter', weight: 'bold', size: 14, color: COL.textOnGold }));

    // 3-stat strip
    const statsRow = mkFrame({ dir: 'HORIZONTAL', gap: 8 });
    addChild(body, statsRow, { hSize: 'FILL' });
    const winStats = [
      { v: '16/16', k: 'Keping' },
      { v: '00:48', k: 'Waktu' },
      { v: '0', k: 'Salah' }
    ];
    for (let i = 0; i < winStats.length; i++) {
      const ws = winStats[i];
      const c = mkFrame({
        dir: 'VERTICAL', pad: 12, gap: 3, cornerRadius: 14, fills: solid(COL.surface),
        strokes: solid(COL.borderSubtle, 0.22), strokeWeight: 1, counterAlign: 'CENTER'
      });
      addChild(statsRow, c, { hSize: 'FILL' });
      addChild(c, mkText(ws.v, { font: 'lora', weight: 'bold', size: 18, color: COL.textGoldTitle }));
      addChild(c, mkText(ws.k, { font: 'inter', weight: 'medium', size: 11.5, color: COL.textMuted }));
    }

    const playAgain = mkFrame({
      dir: 'HORIZONTAL', h: 48, cornerRadius: 14, fills: solid(COL.goldFab),
      primarySizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
    });
    addChild(body, playAgain, { hSize: 'FILL' });
    addChild(playAgain, mkText('Main Lagi', { font: 'inter', weight: 'bold', size: 14, color: COL.textOnGold }));

    const pickOther = mkFrame({
      dir: 'HORIZONTAL', h: 48, cornerRadius: 14, fills: solid(COL.surface),
      strokes: solid(COL.borderSubtle, 0.35), strokeWeight: 1,
      primarySizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
    });
    addChild(body, pickOther, { hSize: 'FILL' });
    addChild(pickOther, mkText('Pilih Candi Lain', { font: 'inter', weight: 'semibold', size: 14, color: COL.textGoldSoft }));

    frames['12'] = s;
    reportProgress(12, '12 — Puzzle: Selesai (Menang)');
  }

  // 13 — Puzzle: Waktu Habis
  {
    const s = mkScreen(page, '13 — Puzzle: Waktu Habis', X(2), y, COL.canvas, true);
    const body = mkFrame({
      name: 'PuzzleTimeUpBody', dir: 'VERTICAL', w: 390, x: 0, y: 44, px: 24, pt: 64, pb: 30, gap: 16,
      counterSizing: 'FIXED', counterAlign: 'CENTER'
    });
    s.appendChild(body);

    const clockCircle = mkFrame({
      dir: 'HORIZONTAL', w: 80, h: 80, cornerRadius: 40,
      fills: solid(COL.dialogIconBg), strokes: solid(COL.dialogBorderRed, 0.45), strokeWeight: 1.5,
      primarySizing: 'FIXED', counterSizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
    });
    addChild(body, clockCircle);
    addChild(clockCircle, mkIcon('clock', 36, COL.dialogDangerText));

    addChild(body, mkText('Waktu Habis!', { font: 'lora', weight: 'bold', size: 26, color: COL.textPrimary, align: 'CENTER' }));

    const zeroPill = mkFrame({
      dir: 'HORIZONTAL', px: 16, py: 7, cornerRadius: 16,
      fills: solid(COL.pill), strokes: solid(COL.borderSubtle, 0.25), strokeWeight: 1
    });
    addChild(body, zeroPill);
    addChild(zeroPill, mkText('0 Poin', { font: 'inter', weight: 'bold', size: 13.5, color: COL.textMuted }));

    addChild(body, mkText('9 dari 16 keping foto terpasang sebelum timer 01:30 berakhir. Coba susun kembali atau pilih candi lainnya.', {
      font: 'inter', weight: 'regular', size: 13, lh: 19, color: COL.textMuted, align: 'CENTER', w: 310
    }));

    addChild(body, mkFrame({ h: 24 }));

    const retryBtn = mkFrame({
      dir: 'HORIZONTAL', h: 48, cornerRadius: 14, fills: solid(COL.goldFab),
      primarySizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
    });
    addChild(body, retryBtn, { hSize: 'FILL' });
    addChild(retryBtn, mkText('Coba Lagi', { font: 'inter', weight: 'bold', size: 14, color: COL.textOnGold }));

    const pickOther = mkFrame({
      dir: 'HORIZONTAL', h: 48, cornerRadius: 14, fills: solid(COL.surface),
      strokes: solid(COL.borderSubtle, 0.35), strokeWeight: 1,
      primarySizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
    });
    addChild(body, pickOther, { hSize: 'FILL' });
    addChild(pickOther, mkText('Pilih Candi Lain', { font: 'inter', weight: 'semibold', size: 14, color: COL.textGoldSoft }));

    frames['13'] = s;
    reportProgress(13, '13 — Puzzle: Waktu Habis');
  }

  // 14 — Kuis: Pertanyaan
  {
    const s = mkScreen(page, '14 — Kuis: Pertanyaan', X(3), y, COL.jelajahBg, true);
    const body = mkFrame({
      name: 'KuisQuestionBody', dir: 'VERTICAL', w: 390, x: 0, y: 44, px: 20, pt: 8, pb: 96, gap: 12,
      counterSizing: 'FIXED'
    });
    s.appendChild(body);

    addTopHeader(body, 'Kuis', null, 'help');

    // Segmented Tab Switcher: Kuis | Papan peringkat
    const switcher = mkFrame({
      dir: 'HORIZONTAL', pad: 4, gap: 4, cornerRadius: 14, fills: solid(COL.surface)
    });
    addChild(body, switcher, { hSize: 'FILL' });
    const tK = mkFrame({ dir: 'HORIZONTAL', h: 36, cornerRadius: 11, fills: solid(COL.kuisTab), primarySizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER' });
    addChild(switcher, tK, { hSize: 'FILL' });
    addChild(tK, mkText('Kuis', { font: 'inter', weight: 'bold', size: 13, color: COL.textOnGold }));
    const tL = mkFrame({ dir: 'HORIZONTAL', h: 36, cornerRadius: 11, fills: [], primarySizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER' });
    addChild(switcher, tL, { hSize: 'FILL' });
    addChild(tL, mkText('Papan peringkat', { font: 'inter', weight: 'semibold', size: 13, color: COL.textMuted }));

    // Progress strip
    const pRow = mkFrame({ dir: 'HORIZONTAL', primaryAlign: 'SPACE_BETWEEN', counterAlign: 'CENTER' });
    addChild(body, pRow, { hSize: 'FILL' });
    addChild(pRow, mkText('Soal 1 dari 10', { font: 'inter', weight: 'semibold', size: 12, color: COL.textGoldSoft }));
    addChild(pRow, mkText('BOROBUDUR · BENTUK', { font: 'inter', weight: 'bold', size: 10.5, ls: 0.7, color: COL.kuisGold }));

    const progBg = mkFrame({ h: 5, cornerRadius: 3, fills: solid(COL.surface) });
    addChild(body, progBg, { hSize: 'FILL' });
    progBg.appendChild(mkRect(42, 5, { color: COL.goldFab, cornerRadius: 3, x: 0, y: 0 }));

    addChild(body, mkFrame({
      w: 350, h: 112, cornerRadius: 14, fills: imgPaint('borobudurbg', 'FILL'),
      strokes: solid(COL.borderMedia, 0.25), strokeWeight: 1
    }));

    addChild(body, mkText('Candi manakah yang memiliki 72 stupa berlubang?', {
      font: 'lora', weight: 'semibold', size: 17.5, lh: 23, color: COL.textPrimary, w: 350
    }));

    const opts = [
      { l: 'A', txt: 'Candi Mendut', sel: false },
      { l: 'B', txt: 'Candi Borobudur', sel: true },
      { l: 'C', txt: 'Candi Plaosan', sel: false },
      { l: 'D', txt: 'Candi Sewu', sel: false }
    ];
    for (let i = 0; i < opts.length; i++) {
      const o = opts[i];
      const optCard = mkFrame({
        dir: 'HORIZONTAL', px: 14, py: 11, gap: 10, cornerRadius: 12,
        fills: solid(o.sel ? COL.kuisStatus : COL.surface),
        strokes: solid(o.sel ? COL.borderFab : COL.borderSubtle, o.sel ? 0.9 : 0.22),
        strokeWeight: 1, counterAlign: 'CENTER'
      });
      addChild(body, optCard, { hSize: 'FILL' });
      addChild(optCard, mkText(o.l + '.', { font: 'inter', weight: 'bold', size: 13, color: o.sel ? COL.textOnGold : COL.kuisGold }));
      addChild(optCard, mkText(o.txt, { font: 'inter', weight: o.sel ? 'bold' : 'medium', size: 13, color: o.sel ? COL.textOnGold : COL.textPrimary }));
    }

    const checkBtn = mkFrame({
      dir: 'HORIZONTAL', h: 46, cornerRadius: 14, fills: solid(COL.goldFab),
      primarySizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
    });
    addChild(body, checkBtn, { hSize: 'FILL' });
    addChild(checkBtn, mkText('Periksa jawaban', { font: 'inter', weight: 'bold', size: 13.5, color: COL.textOnGold }));

    // AI locked during active quiz
    addBottomNav(s, 'kuis', true);
    frames['14'] = s;
    reportProgress(14, '14 — Kuis: Pertanyaan');
  }

  // 15 — Kuis: Pembahasan
  {
    const s = mkScreen(page, '15 — Kuis: Pembahasan', X(4), y, COL.jelajahBg, true);
    const body = mkFrame({
      name: 'KuisExplainBody', dir: 'VERTICAL', w: 390, x: 0, y: 44, px: 20, pt: 8, pb: 96, gap: 12,
      counterSizing: 'FIXED'
    });
    s.appendChild(body);

    addTopHeader(body, 'Kuis', null, 'help');

    // Correct feedback banner (#475C3E)
    const banner = mkFrame({
      dir: 'VERTICAL', pad: 14, gap: 6, cornerRadius: 16,
      fills: solid(COL.greenOk), strokes: solid(COL.borderSubtle, 0.35), strokeWeight: 1
    });
    addChild(body, banner, { hSize: 'FILL' });
    const bh = mkFrame({ dir: 'HORIZONTAL', gap: 8, counterAlign: 'CENTER' });
    addChild(banner, bh);
    addChild(bh, mkIcon('checkCircle', 18, COL.creamText));
    addChild(bh, mkText('Tepat sekali!', { font: 'lora', weight: 'bold', size: 17, color: COL.creamText }));
    addChild(banner, mkText('Candi Borobudur memiliki 72 stupa berlubang yang tersusun melingkar di tiga teras Arupadhatu, mengelilingi satu stupa induk terbesar di puncaknya.', {
      font: 'inter', weight: 'regular', size: 12, lh: 17.5, color: COL.creamText, w: 322
    }));
    addChild(banner, mkText('Sumber: UNESCO - Borobudur Temple Compounds', { font: 'inter', weight: 'medium', size: 10.5, color: COL.textGoldBadge }));

    // Compact options result
    const optOk = mkFrame({
      dir: 'HORIZONTAL', px: 14, py: 10, gap: 8, cornerRadius: 12,
      fills: solid(COL.greenOk, 0.72), strokes: solid('#89B079', 0.6), strokeWeight: 1, counterAlign: 'CENTER'
    });
    addChild(body, optOk, { hSize: 'FILL' });
    addChild(optOk, mkIcon('check', 15, COL.creamText));
    addChild(optOk, mkText('B. Candi Borobudur (Jawaban Tepat)', { font: 'inter', weight: 'bold', size: 12.5, color: COL.creamText }));

    const optWrong = mkFrame({
      dir: 'HORIZONTAL', px: 14, py: 10, gap: 8, cornerRadius: 12,
      fills: solid(COL.redErr, 0.55), strokes: solid(COL.dialogBorderRed, 0.4), strokeWeight: 1, counterAlign: 'CENTER'
    });
    addChild(body, optWrong, { hSize: 'FILL' });
    addChild(optWrong, mkIcon('close', 14, COL.dialogDangerText));
    addChild(optWrong, mkText('A. Candi Mendut', { font: 'inter', weight: 'medium', size: 12.5, color: COL.dialogDangerText }));

    // Deep dive card
    const deep = mkFrame({
      dir: 'VERTICAL', pad: 14, gap: 6, cornerRadius: 16,
      fills: solid(COL.surface), strokes: solid(COL.borderSubtle, 0.25), strokeWeight: 1
    });
    addChild(body, deep, { hSize: 'FILL' });
    addChild(deep, mkText('MENGAPA JAWABAN INI TEPAT', { font: 'inter', weight: 'bold', size: 10.5, ls: 0.9, color: COL.kuisGold }));
    addChild(deep, mkText('Susunan Arupadhatu Borobudur', { font: 'lora', weight: 'semibold', size: 15.5, color: COL.textPrimary }));
    addChild(deep, mkText('Di teras melingkar Borobudur terdapat 32, 24, dan 16 stupa berlubang (total 72 stupa) yang masing-masing menaungi arca Buddha.', {
      font: 'inter', weight: 'regular', size: 12, lh: 17.5, color: COL.textMuted, w: 322
    }));

    const nextBtn = mkFrame({
      dir: 'HORIZONTAL', h: 46, cornerRadius: 14, fills: solid(COL.goldFab),
      primarySizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
    });
    addChild(body, nextBtn, { hSize: 'FILL' });
    addChild(nextBtn, mkText('Soal berikutnya', { font: 'inter', weight: 'bold', size: 13.5, color: COL.textOnGold }));

    addBottomNav(s, 'kuis', true);
    frames['15'] = s;
    reportProgress(15, '15 — Kuis: Pembahasan');
  }

  // 16 — Kuis: Hasil Akhir
  {
    const s = mkScreen(page, '16 — Kuis: Hasil Akhir', X(5), y, COL.jelajahBg, true);
    const body = mkFrame({
      name: 'KuisResultBody', dir: 'VERTICAL', w: 390, x: 0, y: 44, px: 20, pt: 10, pb: 96, gap: 14,
      counterSizing: 'FIXED'
    });
    s.appendChild(body);

    addTopHeader(body, 'Kuis', '0/9');

    // Score card
    const scoreCard = mkFrame({
      dir: 'VERTICAL', pad: 18, gap: 10, cornerRadius: 18,
      fills: solid(COL.surface), strokes: solid(COL.borderSubtle, 0.3), strokeWeight: 1, counterAlign: 'CENTER'
    });
    addChild(body, scoreCard, { hSize: 'FILL' });
    addChild(scoreCard, mkText('SKOR AKHIR KUIS', { font: 'inter', weight: 'bold', size: 10.5, ls: 1, color: COL.textEyebrow }));
    addChild(scoreCard, mkText('8 / 10', { font: 'lora', weight: 'bold', size: 40, color: COL.textGoldTitle }));
    addChild(scoreCard, mkText('80% Akurasi', { font: 'inter', weight: 'semibold', size: 13, color: COL.textGoldSoft }));

    const chips = mkFrame({ dir: 'HORIZONTAL', gap: 10 });
    addChild(scoreCard, chips);
    const cOk = mkFrame({ dir: 'HORIZONTAL', px: 12, py: 6, cornerRadius: 12, fills: solid(COL.greenOk) });
    addChild(chips, cOk);
    addChild(cOk, mkText('8 benar', { font: 'inter', weight: 'bold', size: 12, color: COL.creamText }));
    const cErr = mkFrame({ dir: 'HORIZONTAL', px: 12, py: 6, cornerRadius: 12, fills: solid(COL.redErr) });
    addChild(chips, cErr);
    addChild(cErr, mkText('2 salah', { font: 'inter', weight: 'bold', size: 12, color: COL.creamText }));

    // Bonus card
    const bonusCard = mkFrame({
      dir: 'VERTICAL', pad: 14, gap: 6, cornerRadius: 16,
      fills: solid(COL.jelajahCard), strokes: solid(COL.goldFab, 0.45), strokeWeight: 1
    });
    addChild(body, bonusCard, { hSize: 'FILL' });
    addChild(bonusCard, mkText('Bonus penyelesaian +80 poin', { font: 'lora', weight: 'semibold', size: 15.5, color: COL.textGoldBright }));
    addChild(bonusCard, mkText('Bonus sudah masuk, hanya sekali. Membuka hasil atau pembahasan tidak menambah poin.', {
      font: 'inter', weight: 'regular', size: 12, lh: 17, color: COL.textMuted, w: 322
    }));

    // Learning tip
    const tipCard = mkFrame({
      dir: 'HORIZONTAL', pad: 12, gap: 10, cornerRadius: 14,
      fills: solid(COL.surface), strokes: solid(COL.borderSubtle, 0.2), strokeWeight: 1, counterAlign: 'CENTER'
    });
    addChild(body, tipCard, { hSize: 'FILL' });
    addChild(tipCard, mkIcon('compass', 18, COL.textGoldSoft));
    addChild(tipCard, mkText('Lanjutkan belajar di Jelajah untuk menutup kesenjangan dan meningkatkan skor.', {
      font: 'inter', weight: 'regular', size: 12, lh: 17, color: COL.textYear, w: 290
    }));

    const lbBtn = mkFrame({
      dir: 'HORIZONTAL', h: 48, cornerRadius: 14, fills: solid(COL.goldFab),
      primarySizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
    });
    addChild(body, lbBtn, { hSize: 'FILL' });
    addChild(lbBtn, mkText('Lihat Papan Peringkat', { font: 'inter', weight: 'bold', size: 13.5, color: COL.textOnGold }));

    const retryBtn = mkFrame({
      dir: 'HORIZONTAL', h: 44, cornerRadius: 14, fills: solid(COL.surface),
      strokes: solid(COL.borderSubtle, 0.35), strokeWeight: 1,
      primarySizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
    });
    addChild(body, retryBtn, { hSize: 'FILL' });
    addChild(retryBtn, mkText('Ulangi Kuis', { font: 'inter', weight: 'semibold', size: 13.5, color: COL.textGoldSoft }));

    addBottomNav(s, 'kuis', false);
    frames['16'] = s;
    reportProgress(16, '16 — Kuis: Hasil Akhir');
  }

  // 17 — Kuis: Papan Peringkat (Aktif)
  {
    const s = mkScreen(page, '17 — Kuis: Papan Peringkat (Aktif)', X(6), y, COL.jelajahBg, true);
    const body = mkFrame({
      name: 'LeaderboardActiveBody', dir: 'VERTICAL', w: 390, x: 0, y: 44, px: 20, pt: 8, pb: 96, gap: 12,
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

    // Top-3 Podium
    const podium = mkFrame({ dir: 'HORIZONTAL', gap: 8, counterAlign: 'MAX' });
    addChild(body, podium, { hSize: 'FILL' });
    const pod = [
      { rank: '#2', name: 'Nabila', pts: '640 pt', h: 98, col: COL.surfaceElevated },
      { rank: '#1', name: 'Arya', pts: '780 pt', h: 122, col: COL.goldCta },
      { rank: '#3', name: 'Raka', pts: '520 pt', h: 86, col: COL.surface }
    ];
    for (let i = 0; i < pod.length; i++) {
      const p = pod[i];
      const box = mkFrame({
        dir: 'VERTICAL', h: p.h, pad: 10, gap: 4, cornerRadius: 14, fills: solid(p.col),
        strokes: solid(COL.borderSubtle, i === 1 ? 0.85 : 0.25), strokeWeight: 1,
        primarySizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
      });
      addChild(podium, box, { hSize: 'FILL' });
      addChild(box, mkText(p.rank, { font: 'lora', weight: 'bold', size: 16, color: i === 1 ? COL.textOnGold : COL.textGoldTitle }));
      addChild(box, mkText(p.name, { font: 'inter', weight: 'bold', size: 13, color: i === 1 ? COL.textOnGold : COL.textPrimary }));
      addChild(box, mkText(p.pts, { font: 'inter', weight: 'semibold', size: 11.5, color: i === 1 ? COL.textOnGold : COL.textGoldSoft }));
    }

    // Rank 4-6 rows
    const rows = [
      { r: '4', name: 'Kamu', pts: '480 poin', me: true },
      { r: '5', name: 'Dimas', pts: '410 poin', me: false },
      { r: '6', name: 'Sari', pts: '360 poin', me: false }
    ];
    for (let i = 0; i < rows.length; i++) {
      const rw = rows[i];
      const item = mkFrame({
        dir: 'HORIZONTAL', px: 14, py: 10, cornerRadius: 12,
        fills: solid(rw.me ? COL.jelajahCard : COL.surface),
        strokes: solid(rw.me ? COL.goldFab : COL.borderSubtle, rw.me ? 0.75 : 0.2), strokeWeight: 1,
        primaryAlign: 'SPACE_BETWEEN', counterAlign: 'CENTER'
      });
      addChild(body, item, { hSize: 'FILL' });
      addChild(item, mkText('#' + rw.r + '  ' + rw.name, { font: 'inter', weight: rw.me ? 'bold' : 'medium', size: 13, color: rw.me ? COL.textGoldBright : COL.textPrimary }));
      addChild(item, mkText(rw.pts, { font: 'inter', weight: 'semibold', size: 12.5, color: COL.textGoldSoft }));
    }

    // Post-quiz note
    const noteCard = mkFrame({
      dir: 'VERTICAL', pad: 12, gap: 4, cornerRadius: 14,
      fills: solid(COL.surface), strokes: solid(COL.borderSubtle, 0.25), strokeWeight: 1
    });
    addChild(body, noteCard, { hSize: 'FILL' });
    addChild(noteCard, mkText('SETELAH KUIS · Bonus sudah termasuk', { font: 'inter', weight: 'bold', size: 10.5, ls: 0.8, color: COL.kuisGold }));
    addChild(noteCard, mkText('Selisih 40 poin dari Raka di peringkat 3.\nCatatan setelah kuis · Bonus +80 sudah masuk.', {
      font: 'inter', weight: 'regular', size: 11.5, lh: 16.5, color: COL.textMuted, w: 326
    }));

    addBottomNav(s, 'kuis', false);
    frames['17'] = s;
    reportProgress(17, '17 — Kuis: Papan Peringkat (Aktif)');
  }

  // 18 — Kuis: Papan Peringkat (Terkunci Tamu)
  {
    const s = mkScreen(page, '18 — Kuis: Papan Peringkat (Terkunci Tamu)', X(7), y, COL.jelajahBg, true);
    const body = mkFrame({
      name: 'LeaderboardGuestBody', dir: 'VERTICAL', w: 390, x: 0, y: 44, px: 20, pt: 8, pb: 96, gap: 14,
      counterSizing: 'FIXED'
    });
    s.appendChild(body);

    addTopHeader(body, 'Kuis', '0/9');

    const switcher = mkFrame({ dir: 'HORIZONTAL', pad: 4, gap: 4, cornerRadius: 14, fills: solid(COL.surface) });
    addChild(body, switcher, { hSize: 'FILL' });
    const tK = mkFrame({ dir: 'HORIZONTAL', h: 36, cornerRadius: 11, fills: [], primarySizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER' });
    addChild(switcher, tK, { hSize: 'FILL' });
    addChild(tK, mkText('Kuis', { font: 'inter', weight: 'semibold', size: 13, color: COL.textMuted }));
    const tL = mkFrame({ dir: 'HORIZONTAL', h: 36, cornerRadius: 11, fills: solid(COL.kuisTab), primarySizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER' });
    addChild(switcher, tL, { hSize: 'FILL' });
    addChild(tL, mkText('Papan peringkat', { font: 'inter', weight: 'bold', size: 13, color: COL.textOnGold }));

    // Lock card
    const lockCard = mkFrame({
      dir: 'VERTICAL', pad: 22, gap: 12, cornerRadius: 18,
      fills: solid(COL.surface), strokes: solid(COL.borderSubtle, 0.3), strokeWeight: 1,
      counterAlign: 'CENTER'
    });
    addChild(body, lockCard, { hSize: 'FILL' });

    const lockCircle = mkFrame({
      dir: 'HORIZONTAL', w: 58, h: 58, cornerRadius: 29,
      fills: solid(COL.darkWell), strokes: solid(COL.goldFab, 0.55), strokeWeight: 1.5,
      primarySizing: 'FIXED', counterSizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
    });
    addChild(lockCard, lockCircle);
    addChild(lockCircle, mkIcon('lock', 24, COL.textGoldBright));

    addChild(lockCard, mkText('Papan Peringkat Dinonaktifkan', { font: 'lora', weight: 'bold', size: 19, color: COL.textPrimary, align: 'CENTER' }));
    addChild(lockCard, mkText('Kamu sedang berada dalam mode Penjelajah Tamu. Tautkan akun Google untuk membuka Arena Pengetahuan, menyimpan poin jelajahmu secara permanen, dan melihat posisimu di papan peringkat.', {
      font: 'inter', weight: 'regular', size: 12.5, lh: 18, color: COL.textMuted, align: 'CENTER', w: 306
    }));

    const localPts = mkFrame({
      dir: 'HORIZONTAL', px: 12, py: 8, cornerRadius: 10, fills: solid(COL.jelajahCard),
      strokes: solid(COL.borderSubtle, 0.25), strokeWeight: 1
    });
    addChild(lockCard, localPts, { hSize: 'FILL' });
    addChild(localPts, mkText('Poin lokalmu saat ini: 150 poin (otomatis ikut tersimpan saat akun ditautkan).', {
      font: 'inter', weight: 'medium', size: 11.5, lh: 16, color: COL.textGoldSoft, align: 'CENTER', w: 282
    }));

    const linkBtn = mkFrame({
      dir: 'HORIZONTAL', h: 48, gap: 8, cornerRadius: 14, fills: solid(COL.googleBlue),
      primarySizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
    });
    addChild(lockCard, linkBtn, { hSize: 'FILL' });
    addChild(linkBtn, mkIcon('google', 16, '#FFFFFF'));
    addChild(linkBtn, mkText('Tautkan Akun Google', { font: 'inter', weight: 'bold', size: 13.5, color: '#FFFFFF' }));

    addBottomNav(s, 'kuis', false);
    frames['18'] = s;
    reportProgress(18, '18 — Kuis: Papan Peringkat (Terkunci Tamu)');
  }

  // 19 — Asisten AI: Awal (Laras)
  {
    const s = mkScreen(page, '19 — Asisten AI: Awal (Laras)', X(8), y, COL.jelajahCard, true);
    const body = mkFrame({
      name: 'AiInitBody', dir: 'VERTICAL', w: 390, x: 0, y: 44, px: 20, pt: 8, pb: 90, gap: 14,
      counterSizing: 'FIXED'
    });
    s.appendChild(body);

    addSubHeaderBar(body, 'Laras · Teman belajar budayamu');

    addChild(body, mkText('Apa yang ingin kamu\nketahui?', {
      font: 'lora', weight: 'semibold', size: 26, lh: 33, color: COL.textPrimary, w: 350
    }));

    // Laras greeting bubble (#C9C1AE)
    const greet = mkFrame({
      dir: 'VERTICAL', pad: 14, gap: 6, cornerRadius: 16,
      fills: solid(COL.aiBubble)
    });
    addChild(body, greet, { hSize: 'FILL' });
    addChild(greet, mkText('Laras', { font: 'inter', weight: 'bold', size: 11, color: COL.inkMuted }));
    addChild(greet, mkText('Halo, Penjelajah! Mau menjelajahi candi atau ingin mengetahui dari kapan si candi itu dibentuk?', {
      font: 'inter', weight: 'medium', size: 13, lh: 19, color: COL.inkDark, w: 322
    }));

    addChild(body, mkText('TOPIK SARAN', { font: 'inter', weight: 'bold', size: 10.5, ls: 0.9, color: COL.textGoldBadge }));

    const suggestions = [
      { icon: 'temple', text: 'Jelaskan Candi Borobudur' },
      { icon: 'book', text: 'Dari Kapan Candi Pertama kali dibentuk?' },
      { icon: 'culture', text: 'Candi yang paling tua yaitu candi?' }
    ];
    for (let i = 0; i < suggestions.length; i++) {
      const sg = suggestions[i];
      const sc = mkFrame({
        dir: 'HORIZONTAL', px: 14, py: 12, gap: 10, cornerRadius: 14,
        fills: solid(COL.surface), strokes: solid(COL.borderSubtle, 0.28), strokeWeight: 1,
        counterAlign: 'CENTER'
      });
      addChild(body, sc, { hSize: 'FILL' });
      addChild(sc, mkIcon(sg.icon, 18, COL.textGoldBright));
      addChild(sc, mkText(sg.text, { font: 'inter', weight: 'medium', size: 13, color: COL.textPrimary, w: 280 }));
    }

    // Input bar pinned bottom
    const inputBar = mkFrame({
      name: 'AiInputBar', dir: 'HORIZONTAL', w: 350, h: 50, x: 20, y: 774, px: 14, gap: 10, cornerRadius: 25,
      fills: solid(COL.darkWell), strokes: solid(COL.borderSubtle, 0.35), strokeWeight: 1,
      primarySizing: 'FIXED', counterSizing: 'FIXED', primaryAlign: 'SPACE_BETWEEN', counterAlign: 'CENTER'
    });
    addChild(inputBar, mkText('Tanya seputar candi Jawa Tengah...', { font: 'inter', weight: 'regular', size: 12.5, color: COL.textCounter }));
    const sendCircle = mkFrame({
      dir: 'HORIZONTAL', w: 34, h: 34, cornerRadius: 17, fills: solid(COL.goldFab),
      primarySizing: 'FIXED', counterSizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
    });
    addChild(sendCircle, mkIcon('send', 15, COL.textOnGold));
    addChild(inputBar, sendCircle);
    s.appendChild(inputBar);

    frames['19'] = s;
    reportProgress(19, '19 — Asisten AI: Awal (Laras)');
  }

  // 20 — Asisten AI: Mode Chat & Loading
  {
    const s = mkScreen(page, '20 — Asisten AI: Mode Chat & Loading', X(9), y, COL.jelajahCard, true);
    const body = mkFrame({
      name: 'AiChatBody', dir: 'VERTICAL', w: 390, x: 0, y: 44, px: 20, pt: 8, pb: 90, gap: 12,
      counterSizing: 'FIXED'
    });
    s.appendChild(body);

    // Header with trash clear button
    const hdr = mkFrame({
      dir: 'HORIZONTAL', h: 44, primarySizing: 'FIXED', primaryAlign: 'SPACE_BETWEEN', counterAlign: 'CENTER'
    });
    addChild(body, hdr, { hSize: 'FILL' });
    const left = mkFrame({ dir: 'HORIZONTAL', gap: 10, counterAlign: 'CENTER' });
    addChild(hdr, left);
    const bBtn = mkFrame({ dir: 'HORIZONTAL', w: 34, h: 34, cornerRadius: 17, fills: solid(COL.pill), primarySizing: 'FIXED', counterSizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER' });
    addChild(left, bBtn);
    addChild(bBtn, mkIcon('back', 17, COL.textPrimary));
    addChild(left, mkText('Laras · Teman belajar budayamu', { font: 'lora', weight: 'semibold', size: 15.5, color: COL.textPrimary }));
    const trBtn = mkFrame({ dir: 'HORIZONTAL', w: 34, h: 34, cornerRadius: 17, fills: solid(COL.surface), strokes: solid(COL.borderSubtle, 0.25), strokeWeight: 1, primarySizing: 'FIXED', counterSizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER' });
    addChild(hdr, trBtn);
    addChild(trBtn, mkIcon('trash', 16, COL.textGoldSoft));

    // Greeting bubble
    const b1 = mkFrame({ dir: 'VERTICAL', pad: 12, gap: 4, cornerRadius: 16, fills: solid(COL.aiBubble) });
    addChild(body, b1, { hSize: 'FILL' });
    addChild(b1, mkText('Laras', { font: 'inter', weight: 'bold', size: 11, color: COL.inkMuted }));
    addChild(b1, mkText('Halo, Penjelajah! Mau menjelajahi candi atau ingin mengetahui dari kapan si candi itu dibentuk?', { font: 'inter', weight: 'regular', size: 12.5, lh: 17.5, color: COL.inkDark, w: 326 }));

    // Right user bubble 1
    const uRow1 = mkFrame({ dir: 'HORIZONTAL', primaryAlign: 'MAX' });
    addChild(body, uRow1, { hSize: 'FILL' });
    const u1 = mkFrame({ dir: 'HORIZONTAL', px: 14, py: 10, cornerRadius: 16, fills: solid(COL.goldFab) });
    addChild(uRow1, u1);
    addChild(u1, mkText('Jelaskan Candi Borobudur', { font: 'inter', weight: 'semibold', size: 12.5, color: COL.textOnGold }));

    // Laras reply
    const b2 = mkFrame({ dir: 'VERTICAL', pad: 12, gap: 4, cornerRadius: 16, fills: solid(COL.aiBubble) });
    addChild(body, b2, { hSize: 'FILL' });
    addChild(b2, mkText('Laras', { font: 'inter', weight: 'bold', size: 11, color: COL.inkMuted }));
    addChild(b2, mkText('Candi Borobudur dibangun Dinasti Syailendra pada abad ke-8 hingga ke-9 Masehi sebagai monumen Buddha Mahayana dengan 3 tingkat kosmologi suci.', { font: 'inter', weight: 'regular', size: 12.5, lh: 17.5, color: COL.inkDark, w: 326 }));

    // Right user bubble 2
    const uRow2 = mkFrame({ dir: 'HORIZONTAL', primaryAlign: 'MAX' });
    addChild(body, uRow2, { hSize: 'FILL' });
    const u2 = mkFrame({ dir: 'HORIZONTAL', px: 14, py: 10, cornerRadius: 16, fills: solid(COL.goldFab) });
    addChild(uRow2, u2);
    addChild(u2, mkText('Kenapa ada 72 stupa berlubang?', { font: 'inter', weight: 'semibold', size: 12.5, color: COL.textOnGold }));

    // Loading bubble
    const loadBubble = mkFrame({
      name: 'AiLoadingBubble',
      dir: 'HORIZONTAL', px: 14, py: 12, gap: 10, cornerRadius: 16,
      fills: solid(COL.surface), strokes: solid(COL.borderSubtle, 0.35), strokeWeight: 1, counterAlign: 'CENTER'
    });
    addChild(body, loadBubble);
    addChild(loadBubble, mkIcon('sparkle', 16, COL.textGoldBright));
    addChild(loadBubble, mkText('Laras sedang berpikir...', { font: 'inter', weight: 'medium', size: 12.5, color: COL.textGoldSoft }));

    const inputBar = mkFrame({
      dir: 'HORIZONTAL', w: 350, h: 50, x: 20, y: 774, px: 14, gap: 10, cornerRadius: 25,
      fills: solid(COL.darkWell), strokes: solid(COL.borderSubtle, 0.35), strokeWeight: 1,
      primarySizing: 'FIXED', counterSizing: 'FIXED', primaryAlign: 'SPACE_BETWEEN', counterAlign: 'CENTER'
    });
    addChild(inputBar, mkText('Tulis pertanyaan lanjutan...', { font: 'inter', weight: 'regular', size: 12.5, color: COL.textCounter }));
    const sendCircle = mkFrame({
      dir: 'HORIZONTAL', w: 34, h: 34, cornerRadius: 17, fills: solid(COL.goldFab),
      primarySizing: 'FIXED', counterSizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
    });
    addChild(sendCircle, mkIcon('send', 15, COL.textOnGold));
    addChild(inputBar, sendCircle);
    s.appendChild(inputBar);

    frames['20'] = s;
    reportProgress(20, '20 — Asisten AI: Mode Chat & Loading');
  }

  // 21 — Profil: Paspor Candi
  {
    const s = mkScreen(page, '21 — Profil: Paspor Candi', X(10), y, COL.pasporBg, true);
    const body = mkFrame({
      name: 'PasporBody', dir: 'VERTICAL', w: 390, x: 0, y: 44, px: 20, pt: 8, pb: 96, gap: 14,
      counterSizing: 'FIXED'
    });
    s.appendChild(body);

    addTopHeader(body, 'Paspor', null, 'settings');

    // Cream Passport Card (#EFE6D5)
    const card = mkFrame({
      name: 'PassportCreamCard', dir: 'VERTICAL', pad: 18, gap: 12, cornerRadius: 20,
      fills: solid(COL.pasporCream), strokes: solid(COL.borderSubtle, 0.55), strokeWeight: 1.2
    });
    addChild(body, card, { hSize: 'FILL' });
    addChild(card, mkText('LAKON · PASPOR · TAMU01', { font: 'inter', weight: 'bold', size: 10.5, ls: 1.1, color: COL.inkSoft }));

    const profileRow = mkFrame({ dir: 'HORIZONTAL', gap: 12, counterAlign: 'CENTER' });
    addChild(card, profileRow, { hSize: 'FILL' });
    const av = mkFrame({
      dir: 'HORIZONTAL', w: 50, h: 50, cornerRadius: 25, fills: solid(COL.goldAvatar),
      primarySizing: 'FIXED', counterSizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
    });
    addChild(profileRow, av);
    addChild(av, mkText('PT', { font: 'lora', weight: 'bold', size: 18, color: COL.inkDark }));

    const nmCol = mkFrame({ dir: 'VERTICAL', gap: 2 });
    addChild(profileRow, nmCol, { hSize: 'FILL' });
    addChild(nmCol, mkText('Penjelajah Tamu', { font: 'lora', weight: 'bold', size: 18, color: COL.inkDark }));
    addChild(nmCol, mkText('Penjelajah Nusantara', { font: 'inter', weight: 'medium', size: 12, color: COL.inkMuted }));

    const editPill = mkFrame({
      dir: 'HORIZONTAL', gap: 5, px: 10, py: 6, cornerRadius: 12, fills: solid(COL.pasporBtn)
    });
    addChild(profileRow, editPill);
    addChild(editPill, mkIcon('edit', 12, COL.pasporCream));
    addChild(editPill, mkText('Ubah profil', { font: 'inter', weight: 'semibold', size: 11, color: COL.pasporCream }));

    addChild(card, mkRect(314, 1, { color: COL.inkSoft, opacity: 0.25 }));

    const metRow = mkFrame({ dir: 'HORIZONTAL', gap: 8 });
    addChild(card, metRow, { hSize: 'FILL' });
    const pm = [
      { v: '0/9', k: 'Pelajaran' },
      { v: '150', k: 'Poin' },
      { v: '—', k: 'Peringkat\n(Tautkan akun)' }
    ];
    for (let i = 0; i < pm.length; i++) {
      const m = pm[i];
      const mc = mkFrame({ dir: 'VERTICAL', gap: 2, counterAlign: 'CENTER' });
      addChild(metRow, mc, { hSize: 'FILL' });
      addChild(mc, mkText(m.v, { font: 'lora', weight: 'bold', size: 19, color: COL.inkDark, align: 'CENTER' }));
      addChild(mc, mkText(m.k, { font: 'inter', weight: 'medium', size: 11, lh: 14, color: COL.inkMuted, align: 'CENTER' }));
    }

    addChild(body, mkText('LANGKAH PERJALANANMU', { font: 'inter', weight: 'bold', size: 11, ls: 1, color: COL.textEyebrow }));

    const steps = [
      { icon: 'history', title: 'Riwayat belajar', sub: 'Daftar materi tuntas & tersisa dari 9 candi' },
      { icon: 'award', title: 'Detail pencapaian', sub: 'Target Penjaga Warisan · 0/9 selesai' }
    ];
    for (let i = 0; i < steps.length; i++) {
      const st = steps[i];
      const sc = mkFrame({
        dir: 'HORIZONTAL', pad: 14, gap: 12, cornerRadius: 16,
        fills: solid(COL.surface), strokes: solid(COL.borderSubtle, 0.22), strokeWeight: 1, counterAlign: 'CENTER'
      });
      addChild(body, sc, { hSize: 'FILL' });
      const ic = mkFrame({
        dir: 'HORIZONTAL', w: 40, h: 40, cornerRadius: 12, fills: solid(COL.pasporBtn),
        primarySizing: 'FIXED', counterSizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
      });
      addChild(sc, ic);
      addChild(ic, mkIcon(st.icon, 18, COL.textGoldBright));
      const tCol = mkFrame({ dir: 'VERTICAL', gap: 2 });
      addChild(sc, tCol, { hSize: 'FILL' });
      addChild(tCol, mkText(st.title, { font: 'lora', weight: 'semibold', size: 15, color: COL.textPrimary }));
      addChild(tCol, mkText(st.sub, { font: 'inter', weight: 'regular', size: 11.5, color: COL.textMuted, w: 225 }));
      addChild(sc, mkIcon('chevronRight', 16, COL.textGoldSoft));
    }

    addBottomNav(s, 'profil', false);
    frames['21'] = s;
    reportProgress(21, '21 — Profil: Paspor Candi');
  }

  // 22 — Profil: Jejak Perjalanan & Bagikan
  {
    const s = mkScreen(page, '22 — Profil: Jejak Perjalanan & Bagikan', X(11), y, COL.pasporBg, true);
    const body = mkFrame({
      name: 'PasporShareBody', dir: 'VERTICAL', w: 390, x: 0, y: 44, px: 20, pt: 10, pb: 96, gap: 14,
      counterSizing: 'FIXED'
    });
    s.appendChild(body);

    // Makna Jejak Budayamu
    const makna = mkFrame({
      dir: 'VERTICAL', pad: 16, gap: 8, cornerRadius: 18,
      fills: solid(COL.surface), strokes: solid(COL.borderSubtle, 0.25), strokeWeight: 1
    });
    addChild(body, makna, { hSize: 'FILL' });
    addChild(makna, mkText('MAKNA JEJAK BUDAYAMU', { font: 'inter', weight: 'bold', size: 11, ls: 1, color: COL.textEyebrow }));
    addChild(makna, mkText('Sembilan candi menanti untuk dibaca hingga tuntas. Poin dan peringkat mencatat hal berbeda; bonus kuis tidak otomatis membuka Penjaga Warisan atau menambah pelajaran tuntas.', {
      font: 'inter', weight: 'regular', size: 12.5, lh: 18.5, color: COL.textYear, w: 318
    }));

    // Jejak perjalanan card
    const jejak = mkFrame({
      dir: 'VERTICAL', pad: 16, gap: 14, cornerRadius: 18,
      fills: solid(COL.surface), strokes: solid(COL.borderSubtle, 0.25), strokeWeight: 1
    });
    addChild(body, jejak, { hSize: 'FILL' });
    const jh = mkFrame({ dir: 'HORIZONTAL', primaryAlign: 'SPACE_BETWEEN', counterAlign: 'CENTER' });
    addChild(jejak, jh, { hSize: 'FILL' });
    addChild(jh, mkText('Jejak perjalanan', { font: 'lora', weight: 'semibold', size: 17, color: COL.textPrimary }));
    addChild(jh, mkText('0/9 (0%)', { font: 'inter', weight: 'bold', size: 12.5, color: COL.textGoldBright }));

    // 3 circular 3D thumbnails
    const thumbsRow = mkFrame({ dir: 'HORIZONTAL', gap: 14, counterAlign: 'CENTER' });
    addChild(jejak, thumbsRow);
    const tKeys = ['3d_borobudur', '3d_mendut', '3d_pawon'];
    for (let i = 0; i < tKeys.length; i++) {
      addChild(thumbsRow, mkFrame({
        w: 64, h: 64, cornerRadius: 32, fills: imgPaint(tKeys[i], 'FIT'),
        strokes: solid(COL.borderMedia, 0.35), strokeWeight: 1.2
      }));
    }

    const pTrack = mkFrame({ h: 7, cornerRadius: 4, fills: solid(COL.darkWell) });
    addChild(jejak, pTrack, { hSize: 'FILL' });
    pTrack.appendChild(mkRect(14, 7, { color: COL.goldFab, cornerRadius: 4, x: 0, y: 0 }));

    // Bagikan paspor CTA
    const shareBtn = mkFrame({
      dir: 'HORIZONTAL', h: 48, gap: 8, cornerRadius: 14,
      fills: solid(COL.goldFab), primarySizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
    });
    addChild(body, shareBtn, { hSize: 'FILL' });
    addChild(shareBtn, mkIcon('share', 17, COL.textOnGold));
    addChild(shareBtn, mkText('Bagikan paspor', { font: 'inter', weight: 'bold', size: 14, color: COL.textOnGold }));

    addBottomNav(s, 'profil', false);
    frames['22'] = s;
    reportProgress(22, '22 — Profil: Jejak Perjalanan & Bagikan');
  }

  // 23 — Paspor: Pencapaian (Target 0/9)
  {
    const s = mkScreen(page, '23 — Paspor: Pencapaian (Target 0/9)', X(12), y, COL.pasporBg, true);
    const body = mkFrame({
      name: 'AchievementLockedBody', dir: 'VERTICAL', w: 390, x: 0, y: 44, px: 20, pt: 8, pb: 26, gap: 14,
      counterSizing: 'FIXED'
    });
    s.appendChild(body);

    addChild(body, mkText('PENCAPAIAN · PROGRES BELAJAR', { font: 'inter', weight: 'bold', size: 10.5, ls: 0.9, color: COL.textEyebrow }));
    addSubHeaderBar(body, 'Pencapaian');

    // Locked medallion card
    const medCard = mkFrame({
      dir: 'VERTICAL', pad: 18, gap: 12, cornerRadius: 18,
      fills: solid(COL.surface), strokes: solid(COL.borderSubtle, 0.25), strokeWeight: 1, counterAlign: 'CENTER'
    });
    addChild(body, medCard, { hSize: 'FILL' });
    const medIcon = mkFrame({
      dir: 'HORIZONTAL', w: 68, h: 68, cornerRadius: 34,
      fills: solid(COL.darkWell), strokes: solid(COL.borderSubtle, 0.35), strokeWeight: 1.5,
      primarySizing: 'FIXED', counterSizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
    });
    addChild(medCard, medIcon);
    addChild(medIcon, mkIcon('award', 30, COL.textCounter));
    addChild(medCard, mkText('Penjaga Warisan', { font: 'lora', weight: 'bold', size: 20, color: COL.textPrimary }));

    const stPill = mkFrame({ dir: 'HORIZONTAL', gap: 6, px: 12, py: 5, cornerRadius: 12, fills: solid(COL.pill), counterAlign: 'CENTER' });
    addChild(medCard, stPill);
    addChild(stPill, mkIcon('lock', 12, COL.textMuted));
    addChild(stPill, mkText('Terkunci · 0/9 Tuntas', { font: 'inter', weight: 'semibold', size: 11.5, color: COL.textMuted }));

    const pTrack = mkFrame({ h: 7, cornerRadius: 4, fills: solid(COL.darkWell) });
    addChild(medCard, pTrack, { hSize: 'FILL' });
    addChild(medCard, mkText('Target: 9/9 pelajaran tuntas. Bonus kuis menambah poin, bukan ketuntasan pelajaran.', {
      font: 'inter', weight: 'regular', size: 12, lh: 17, color: COL.textMuted, align: 'CENTER', w: 310
    }));

    // Milestone checklist rows
    const milestones = [
      { n: '1', t: 'Jelajahi 3 Candi Pertama', d: '0 / 3 tuntas' },
      { n: '2', t: 'Jelajahi 6 Candi Nusantara', d: '0 / 6 tuntas' },
      { n: '3', t: 'Penjaga Warisan Penuh', d: '0 / 9 tuntas' }
    ];
    for (let i = 0; i < milestones.length; i++) {
      const m = milestones[i];
      const row = mkFrame({
        dir: 'HORIZONTAL', pad: 12, gap: 12, cornerRadius: 14,
        fills: solid(COL.surface), strokes: solid(COL.borderSubtle, 0.2), strokeWeight: 1, counterAlign: 'CENTER'
      });
      addChild(body, row, { hSize: 'FILL' });
      const nc = mkFrame({
        dir: 'HORIZONTAL', w: 32, h: 32, cornerRadius: 16, fills: solid(COL.pasporBtn),
        primarySizing: 'FIXED', counterSizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
      });
      addChild(row, nc);
      addChild(nc, mkText(m.n, { font: 'inter', weight: 'bold', size: 12, color: COL.textGoldSoft }));
      const mc = mkFrame({ dir: 'VERTICAL', gap: 2 });
      addChild(row, mc, { hSize: 'FILL' });
      addChild(mc, mkText(m.t, { font: 'inter', weight: 'semibold', size: 13, color: COL.textPrimary }));
      addChild(mc, mkText(m.d, { font: 'inter', weight: 'regular', size: 11.5, color: COL.textMuted }));
    }

    const link = mkFrame({
      dir: 'HORIZONTAL', h: 44, cornerRadius: 14, fills: solid(COL.pasporBtn),
      primarySizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
    });
    addChild(body, link, { hSize: 'FILL' });
    addChild(link, mkText('Lihat riwayat belajar', { font: 'inter', weight: 'bold', size: 13, color: COL.textGoldSoft }));

    frames['23'] = s;
    reportProgress(23, '23 — Paspor: Pencapaian (Target 0/9)');
  }

  // 24 — Paspor: Riwayat Belajar
  {
    const s = mkScreen(page, '24 — Paspor: Riwayat Belajar', X(13), y, COL.pasporBg, true);
    const body = mkFrame({
      name: 'LearningHistoryBody', dir: 'VERTICAL', w: 390, x: 0, y: 44, px: 20, pt: 8, pb: 20, gap: 10,
      counterSizing: 'FIXED'
    });
    s.appendChild(body);

    addChild(body, mkText('RIWAYAT BELAJAR · SEBELUM KUIS', { font: 'inter', weight: 'bold', size: 10.5, ls: 0.9, color: COL.textEyebrow }));
    addSubHeaderBar(body, 'Riwayat belajar', '0 dari 9 candi tuntas');

    const temples = [
      'Candi Borobudur', 'Candi Prambanan', 'Candi Mendut',
      'Candi Pawon', 'Candi Gedong Songo', 'Candi Plaosan',
      'Candi Sewu', 'Candi Sukuh', 'Candi Cetho'
    ];
    for (let i = 0; i < temples.length; i++) {
      const row = mkFrame({
        dir: 'HORIZONTAL', px: 12, py: 9, gap: 10, cornerRadius: 12,
        fills: solid(COL.surface), strokes: solid(COL.borderSubtle, 0.2), strokeWeight: 1, counterAlign: 'CENTER'
      });
      addChild(body, row, { hSize: 'FILL' });
      const nc = mkFrame({
        dir: 'HORIZONTAL', w: 28, h: 28, cornerRadius: 14, fills: solid(COL.pasporBtn),
        primarySizing: 'FIXED', counterSizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
      });
      addChild(row, nc);
      addChild(nc, mkText('0' + (i + 1), { font: 'inter', weight: 'bold', size: 11, color: COL.textGoldBright }));
      addChild(row, mkText(temples[i], { font: 'lora', weight: 'semibold', size: 13.5, color: COL.textPrimary }), { hSize: 'FILL' });
      addChild(row, mkText('Sejarah · Budaya', { font: 'inter', weight: 'medium', size: 10.5, color: COL.textCounter }));
    }

    const link = mkFrame({
      dir: 'HORIZONTAL', h: 42, cornerRadius: 12, fills: solid(COL.pasporBtn),
      primarySizing: 'FIXED', primaryAlign: 'CENTER', counterAlign: 'CENTER'
    });
    addChild(body, link, { hSize: 'FILL' });
    addChild(link, mkText('Lihat detail pencapaian', { font: 'inter', weight: 'bold', size: 13, color: COL.textGoldSoft }));

    frames['24'] = s;
    reportProgress(24, '24 — Paspor: Riwayat Belajar');
  }

  return frames;
}
