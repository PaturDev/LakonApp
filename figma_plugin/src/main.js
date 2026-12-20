// main.js — Plugin entrypoint & UI message handler

figma.showUI(__html__, { width: 410, height: 390, themeColors: false });

function postMsg(payload) {
  figma.ui.postMessage(payload);
}

function yieldFrame() {
  return new Promise((resolve) => setTimeout(resolve, 4));
}

figma.ui.onmessage = async (msg) => {
  if (!msg || msg.type !== 'generate') return;

  try {
    postMsg({ type: 'progress', current: 0, total: 42, label: 'Memuat font Lora & Inter...' });
    await initFonts();

    postMsg({ type: 'progress', current: 0, total: 42, label: 'Memuat 21 gambar candi asli...' });
    const imgCount = loadAllImages();

    let targetPage;
    if (msg.mode === 'replace_current') {
      targetPage = figma.currentPage;
      await targetPage.loadAsync();
      const existing = targetPage.children.slice();
      for (let i = 0; i < existing.length; i++) {
        existing[i].remove();
      }
      targetPage.name = 'LakonApp — Full UI/UX 42 Screens';
    } else {
      targetPage = figma.createPage();
      targetPage.name = 'LakonApp — Full UI/UX 42 Screens';
      await figma.setCurrentPageAsync(targetPage);
    }

    let varCount = 0;
    let compCount = 0;
    if (msg.includeTokens !== false) {
      postMsg({ type: 'progress', current: 0, total: 42, label: 'Menyinkronkan Design Tokens (57 variabel)...' });
      varCount = await ensureTokens();
      compCount = buildComponentLibrary(targetPage, 100, 4320);
    }

    addSectionHeader(targetPage, 'Row 1 — Layar Utama & Eksplorasi (01–10)', 100, 44);
    addSectionHeader(targetPage, 'Row 2 — Fitur Puzzle, Kuis, AI & Paspor (11–24)', 100, 1084);
    addSectionHeader(targetPage, 'Row 3 — Dialog Konfirmasi, Modal Fullscreen & Bottom Sheets (25–31)', 100, 2124);
    addSectionHeader(targetPage, 'Row 4 — Toast/SnackBar, Loading, Empty, Error & Unlocked States (32–42)', 100, 3164);

    const allFrames = {};
    const reportProgress = (cur, label) => {
      postMsg({ type: 'progress', current: cur, total: 42, label });
    };

    const r1 = buildRow1Screens(targetPage, 140, reportProgress);
    Object.assign(allFrames, r1);
    await yieldFrame();

    const r2 = buildRow2Screens(targetPage, 1180, reportProgress);
    Object.assign(allFrames, r2);
    await yieldFrame();

    const r3 = buildRow3Overlays(targetPage, 2220, allFrames, reportProgress);
    Object.assign(allFrames, r3);
    await yieldFrame();

    const r4 = buildRow4States(targetPage, 3260, allFrames, reportProgress);
    Object.assign(allFrames, r4);
    await yieldFrame();

    const screenList = Object.keys(allFrames).map((k) => allFrames[k]);
    figma.viewport.scrollAndZoomIntoView(screenList);
    figma.notify('Selesai! 42 layar LakonApp (390×844) berhasil dibuat.');

    postMsg({
      type: 'done',
      stats: {
        pageName: targetPage.name,
        screens: screenList.length,
        images: imgCount,
        variables: varCount,
        components: compCount
      }
    });
  } catch (err) {
    const errMsg = err && err.message ? err.message : String(err);
    postMsg({ type: 'error', message: errMsg });
    figma.notify('Error: ' + errMsg, { error: true });
  }
};
